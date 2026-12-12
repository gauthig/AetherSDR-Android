# Test plans

| File | Who runs it | What |
|---|---|---|
| `automated.md` | Claude and CI | Unit tests and mock FlexRadio tests |
| `emulator.md` | Claude | App on the emulator against the mock radio |
| `device-receive.md` | Claude, after asking Garrett | Real phone and real radio, receive only |
| `tx.md` | Garrett | Transmit tests, numbered steps, dummy load where possible |

Results are recorded in each file with date, build version and APK size. The plan files are added with the first feature PR that needs them.
