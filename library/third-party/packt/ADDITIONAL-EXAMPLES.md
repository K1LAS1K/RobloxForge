# Five additional reviewed Packt examples

Exact Git blobs of the supplied MIT archive (Packt, 2020; original LICENSE in this collection). Each complete source body was read before copying. These are educational references, not drop-in scripts:

- Chapter03/CFrameExamples.lua: orientation, local transform and look-at examples; assumes existing parts and an undefined variable in final fragment.
- Chapter03/ConditionalExamples.lua: conditional syntax, assumes predefined part, char and myInstance; snippets are separate.
- Chapter04/LocalExample.lua: client mouse fragment assumes a player variable; not a server input handler.
- Chapter06/Client/Display.lua: local UI display driven by replicated values; assumes GUI and values exist; waits without timeout and does not manage connection teardown.
- Chapter06/Client/Settings.lua: weapon and visual data table. Server must own authoritative settings; do not accept damage/range supplied by a client.

No external code loading or HTTP in these five bodies. Original file identity checked against supplied archive Git blob hashes:
- Chapter03/CFrameExamples.lua: da3662096c09564ba46fe6317b6e6a521046de7b
- Chapter03/ConditionalExamples.lua: fcf83c5991e27d7aa3c0daaf305302646ac26d04
- Chapter04/LocalExample.lua: 399f116c18c1a158297f735970d005efa6fb4132
- Chapter06/Client/Display.lua: bcbac4e762ebf45f6a3d4c1d66d09274b4558108
- Chapter06/Client/Settings.lua: fcb9cde55a45ec69a063223d4af8adc64eb62ece
No original code executed or Studio tested. MIT license retained. See knowledge/security/packt-persistence-review.md for excluded Data modules and replacements.
