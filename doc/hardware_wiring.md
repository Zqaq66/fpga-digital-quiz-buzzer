# Hardware Wiring

## Contestant Buttons

Use the odd pins on J3 to keep all button wires on one side of the connector.

| Group | J3 pin | FPGA pin |
|---:|---:|---|
| 1 | 13 | N17 |
| 2 | 15 | V20 |
| 3 | 17 | R17 |
| 4 | 19 | W19 |
| 5 | 21 | P16 |
| 6 | 23 | Y19 |
| 7 | 25 | R18 |
| 8 | 27 | V18 |

Each button uses this circuit:

```text
J3 signal pin ---- push button ---- GND
J3 signal pin ---- 10 kOhm resistor ---- J3 pin 38, +3.3 V
```

J3 pin 37 or 39 can supply the common GND. The XDC also enables internal
pull-ups, but external 10 kOhm pull-ups improve noise margin.

## Matrix Keypad and Display

The existing IO expansion board connects to J4. Its pin assignments are the
same as the matrix keyboard and seven-segment experiments.

| Keypad value | Function |
|---:|---|
| 0-9 | Numeric input |
| 10 | Enter or exit setup |
| 11 | Reset round |
| 12 | Start round |
| 13 | Select countdown time |
| 14 | Select contestant count |
| 15 | Delete lowest digit |

## Shared LCD Nets

The eight contestant inputs share PCB nets with RGB LCD data outputs. Do not
drive the LCD from this design while those inputs are used as buttons.

## Host Display Layout

```text
Left two digits: countdown or EE
Right two digits: contestant group
```

- Ready: `30 00`
- Early: `EE 02`
- Winner: `18 03`
- Timeout: `00 00`
