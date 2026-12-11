"""Narrow static check of registered API names and arity against Luau declarations."""
import argparse
import json
import re
from pathlib import Path
from forge_pack import ROOT, plan, read_local

DECL = re.compile(r"\bfunction\s+([A-Za-z_]\w*(?:\s*[.:]\s*[A-Za-z_]\w*)+)\s*\(")
API = re.compile(r"([A-Za-z_]\w*)\(([^()]*)\)\Z")
MASK = re.compile(r"""--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\x60(?:\\.|[^\x60\\])*\x60""", re.S)


def strip_literals(source):
    return MASK.sub(lambda m: "".join("\n" if c == "\n" else " " for c in m.group()), source)


def parameters(source, start):
    stack, parts, begin = [], [], start
    pairs = {")": "(", "}": "{", "]": "["}
    for i in range(start, len(source)):
        c = source[i]
        if c in "({[":
            stack.append(c)
        elif c in ")}]":
            if c == ")" and not stack:
                tail = source[begin:i].strip()
                if tail:
                    parts.append(tail)
                elif parts:
                    raise ValueError("empty trailing parameter")
                return parts
            if not stack or stack.pop() != pairs[c]:
                raise ValueError("unbalanced parameter types")
        elif c == "," and not stack:
            part = source[begin:i].strip()
            if not part:
                raise ValueError("empty parameter")
            parts.append(part)
            begin = i + 1
    raise ValueError("unterminated parameter list")


def declarations(source):
    masked = strip_literals(source)
    result = []
    for match in DECL.finditer(masked):
        params = parameters(masked, match.end())
        receiver = re.sub(r"\s+", "", match.group(1))
        names = [p.split(":", 1)[0].strip() for p in params]
        explicit_self = bool(names and names[0] == "self")
        call_params = params[1:] if explicit_self else params
        result.append({
            "declaration": receiver,
            "name": re.split(r"[.:]", receiver)[-1],
            "line": masked.count("\n", 0, match.start()) + 1,
            "parameters": [" ".join(p.split()) for p in params],
            "arity": len(call_params),
            "variadic": bool(call_params and call_params[-1].startswith("...")),
            "explicitSelf": explicit_self,
            "colonSyntax": ":" in receiver,
        })
    return result


def audit_module(module, source):
    found = declarations(source)
    expected = module.get("api")
    if not isinstance(expected, list) or not expected:
        raise ValueError("missing API metadata: " + module["id"])
    issues, matches = [], []
    seen = set()
    for signature in expected:
        match = API.fullmatch(signature) if isinstance(signature, str) else None
        if not match:
            issues.append({"api": signature, "reason": "invalid metadata syntax"})
            continue
        name, raw = match.groups()
        args = [x.strip() for x in raw.split(",")] if raw.strip() else []
        if any(not x for x in args) or signature in seen:
            issues.append({"api": signature, "reason": "empty argument or duplicate signature"})
            continue
        seen.add(signature)
        variadic = bool(args and args[-1] == "...")
        candidates = [d for d in found if d["name"] == name
                      and d["arity"] == len(args) and d["variadic"] == variadic]
        if len(candidates) != 1:
            issues.append({"api": signature, "reason": "missing name/arity" if not candidates else "ambiguous declaration"})
        else:
            matches.append({"api": signature, **candidates[0]})
    return {"id": module["id"], "path": module["path"], "matched": matches,
            "issues": issues, "unlistedDeclarations": [
                d for d in found if not any(m["declaration"] == d["declaration"]
                                            and m["line"] == d["line"] for m in matches)]}


def audit(root, selected=None):
    root = Path(root).resolve()
    registry = json.loads(read_local(root, "registry.json"))
    ids = [m["id"] for m in registry["modules"]]
    manifest, payload = plan(root, selected or ids)
    rows = [audit_module(m, payload[m["path"]].decode("utf-8"))
            for m in manifest["modules"]]
    return {"projectVersion": manifest["projectVersion"], "modulesChecked": len(rows),
            "signaturesMatched": sum(len(r["matched"]) for r in rows),
            "issueCount": sum(len(r["issues"]) for r in rows), "modules": rows,
            "notice": "Static named declaration name/arity evidence only. Not export reachability, type correctness, semantics, or Studio validation."}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("modules", nargs="*")
    parser.add_argument("--check", action="store_true", help="Fail on missing or ambiguous declared API")
    args = parser.parse_args()
    try:
        result = audit(ROOT, args.modules)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        parser.exit(2, f"forge_api: {exc}\n")
    print(json.dumps(result, indent=2))
    if args.check and result["issueCount"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
