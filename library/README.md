# Local code library
Reviewed educational code and original standalone utilities, kept separate from runtime src/. Read the per-source license. Do not mass copy into Studio scripts. Use imports selectively and test in an isolated place.

- third-party/packt/Chapter03: three short, verbatim introductory examples (booleans, numbers, dictionaries). Static text review found no networking, asset loading, or dynamic execution. No runtime test performed.
- animation/PropSampler.luau: pure keyframe interpolation utility for positional and angular prop motion; not automatically installed or tested in Studio.

For new game mechanics, see the knowledge base, then add reusable server/client/shared modules with contracts and tests to src/.

Four additional original Packt Chapter03 examples are stored locally: Table, Vector, Instance and String. See Chapter03/README.md for context and review limitations. No imported example runs automatically.
