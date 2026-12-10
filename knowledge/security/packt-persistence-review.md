# Renewed Packt review: persistence and display

Actual supplied Coding-Roblox-Games-Made-Easy-main.zip files reopened and read. MIT, Packt 2020.

Chapter05/Server/Data.lua (coins/stage) and Chapter06/Server/Data.lua (coins/wins/kills) both use recursive retries on failed GetAsync and SetAsync without an attempt cap or delay. Both use unconditional SetAsync, not conflict detection; setup accepts stored fields without schema checks and updates leaderstats by field name. PlayerRemoving and BindToClose may overlap saves; shutdown loop kicks players after calling save. Autosave every 120 seconds assumes a player still exists. Do not copy these modules into running games. These are reliability and concurrency issues, not evidence of malware.

Chapter05/Client/Effects.lua dispatches by part.Parent.Name without checking part existence or allowed function; assumes every configured group exists and rotates parts every RenderStepped. Chapter04/OtherServiceExamples.lua uses deprecated collision-group calls and only enumerates initial descendants; Chapter03/EventAndMethodExamples.lua uses deprecated BodyForce and example touch handlers. Not retained as auto-running scripts.

Five other small source examples are retained byte-for-byte with license and explicit dependency notes, see library/third-party/packt/ADDITIONAL-EXAMPLES.md. Original replacements: ProfileState (read-failure protection and revision checks), RemoteBudget (bounded player/action state), ValueLabel (explicit UI connection teardown). These are independent primitives, not complete production services; runtime tests pending.
