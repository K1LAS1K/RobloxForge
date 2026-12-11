# Trade Plaza scalar wire contract

Original pure Luau decoder, specific to the two-resource demonstration. parse(kind,...) returns a new validated request or nil and reason. Exact argument counts: refresh (0), invite/join/decline/withdraw/cancel (1 token), confirm (token and revision), offer (token, revision, ore, coins). Tokens are positive safe integers, revision 1–10000, ore 0–100, coins 0–1000. Reject unknown actions, extra/missing arguments, NaN, infinity, tables and non-integers.

Charge all admitted-player requests against the server's RemoteBudget before decoding. Derive acting identity from actual Player, validate membership, consent, proximity, ownership and revision after decoding. Not authentication or a general network schema. Pure CLI spec included.
