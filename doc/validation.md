# Validation Record

Date: 2026-11-27

Tool: Vivado 2020.2

Device: xc7z020clg400-2

## Simulation

Command:

```powershell
.\scripts\run_all_tests.ps1
```

Results:

| Test | Result |
|---|---|
| tb_key_sync_debounce | SIMULATION PASSED |
| tb_tick_generator | SIMULATION PASSED |
| tb_keypad_scan | SIMULATION PASSED |
| tb_alert_generator | SIMULATION PASSED |
| tb_display_chain | SIMULATION PASSED |
| tb_top_quiz_buzzer | SIMULATION PASSED |

Integration coverage:

- default 30 seconds and 8 contestants;
- setup entry and exit;
- fixed-width time input 1-8-9 resulting in 89;
- Key15 deletion and re-entry;
- deleting a field to empty keeps it blank;
- invalid contestant count retained the previous value;
- valid contestant count committed;
- early press displayed EE and group 02;
- Key11 reset;
- Key10 ignored while armed;
- first valid player locked;
- unavailable group ignored;
- same-cycle priority selected the lower group;
- all eight contestant inputs mapped to the correct groups;
- 99 second and 2 player lower/upper boundary checks;
- timeout reached 00 00;
- successful final reset.

Unit coverage also verifies repeated winner beeps, 5 Hz early-warning LED,
2 Hz timeout LED, display blanking and physical segment polarity.

## Synthesis

Result:

```text
Synthesis finished with 0 errors, 0 critical warnings and 0 warnings.
```

## Implementation

Timing:

```text
WNS = 14.386 ns
TNS = 0.000 ns
WHS = 0.052 ns
THS = 0.000 ns
All user specified timing constraints are met.
```

Utilization:

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Slice LUTs | 788 | 53200 | 1.48% |
| Slice Registers | 595 | 106400 | 0.56% |
| Bonded IOB | 33 | 125 | 26.40% |

DRC:

- 0 errors;
- 1 warning: ZPS7-1 PS7 block required.

The ZPS7-1 warning is expected for a pure-PL project on a Zynq device and does
not block bitstream generation.

## Bitstream

Path:

```text
prj/quiz_buzzer/quiz_buzzer.runs/impl_1/top_quiz_buzzer.bit
```

Size: 4,045,675 bytes

SHA-256:

```text
C0F124F8B288B218BBE4D3B39C81EF27DAC5D5DC50AF57FC5D7B7603570AB54E
```

## Environment Notes

- Vivado reports a local Tcl Store write-permission warning for drive C.
  The project uses the installation Tcl Store and builds successfully.
- Vivado Run Manager is blocked by the local Windows `cscript` configuration.
  The verified build uses `scripts/build_direct.tcl`.
- WebTalk cannot persist global settings because the runtime environment does
  not expose a writable application profile path. Bitstream generation still
  completes successfully.

## Hardware Verification

On 2026-12-11, the project owner reported that all acceptance items passed on
the physical board. The verified scope includes:

- all eight J3 buttons and their group-number mapping;
- J3 input pull-ups;
- matrix key numbering 10 through 15;
- seven-segment digit ordering;
- buzzer polarity and LED patterns;
- countdown operation;
- repeated simultaneous-press tests;
- parameter entry, early-press detection, winner display and timeout.

The final presentation embeds the owner's demonstration video as the visual
record of the board-level test.
