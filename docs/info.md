# Motion Tracker

## How it works

Motion Tracker is a digital quadrature encoder processing engine. Two-stage input synchronization, a configurable pair-stability filter, and a legal-transition decoder convert A/B signals into relative position, direction, and unsigned speed measurements. The target is a 10 MHz SKY130 implementation. This is new RTL based on standard quadrature principles; the learning reference is [Jake Drew's QEI](https://github.com/jakedrew/ttsky-verilog-qei). The original baseline physical build was not run.

Forward is defined as AB 00 -> 01 -> 11 -> 10 -> 00. Physical clockwise direction depends on encoder wiring. X1 counts legal A rising edges, X2 counts legal A edges, and X4 counts all legal edges. Position is a 16-bit modulo count. Invalid transitions change both bits, set a sticky error, and do not change position; the decoder then tracks the new state. Direction is the last valid movement, including transitions not counted by X1/X2. Speed counts all accepted legal X4 transitions regardless of position mode, using a programmable window of clock cycles; it is an unsigned magnitude, not RPM. The final cycle of a window is included. Maximum 65535 events per window, at most one per clock. Divide by the encoder's quadrature counts per revolution and window duration to calculate RPM externally. The window is reset when disabled; `speed_valid` stays high after the first complete window until disable/reset. A snapshot may contain an earlier speed result until the next window completes.

A filter value of zero or one bypasses stability qualification (synchronization remains). Values 2 to 15 require that many consecutive synchronized samples of a new AB state. This adds latency and limits the maximum usable edge rate. Asynchronous inputs require adequate dwell time; the design cannot recover missed edges. On enable the filter waits three clock cycles, then qualifies the initial state; the decoder arms without counting that state. Hold AB stable during startup until ready and for one additional clock before motion.

## Interface

- `ui_in[0]` = A
- `ui_in[1]` = B
- `ui_in[5:2]` = address
- `ui_in[6]` = write
- `ui_in[7]` = snapshot
- `uio_in` = 8-bit write data
- `uio_oe` and `uio_out` = zero
- `uo_out` = selected read byte, masked to zero during reset or `ena` low

Encoder inputs are asynchronous; register bus inputs must meet setup and hold timing around the rising clock edge.

| Address | Register | Access | Reset |
|---:|---|---|---:|
| 0 | CONTROL: bit 0 enable, bits 2:1 mode (0=X1, 1=X2, 2=X4, 3 ignored) | R/W | `0x04` |
| 1 | FILTER: bits 3:0 | R/W disabled | `0x01` |
| 2 | WINDOW low | R/W disabled | `0xE8` |
| 3 | WINDOW high | R/W disabled | `0x03` |
| 4 | COMMAND: bit 0 clear position, bit 1 clear error | W disabled; reads zero | — |
| 5 | POSITION snapshot low | R | 0 |
| 6 | POSITION snapshot high | R | 0 |
| 7 | SPEED snapshot low | R | 0 |
| 8 | SPEED snapshot high | R | 0 |
| 9 | STATUS snapshot: bit 0 active, 1 forward, 2 sticky error, 3 speed valid, 4 filter ready | R | 0 |

Window zero acts as one cycle. Reserved reads return zero; unused write bits are ignored. Write enable is sampled on every rising edge, not edge-detected. Disable before changing configuration; CONTROL mode is writable only if previously disabled, and enable can be set in the same write. CONTROL writes while enabled change enable only. `ena` low clears enabled on the next clock; re-enable explicitly. Position and direction persist on disable; snapshots also persist until refreshed. Snapshot captures pre-edge register values each rising edge with snapshot high; deassert after one edge for an atomic multi-byte read. Do not write and snapshot on the same edge if expecting newly written state. Read address is combinational; allow propagation time. Reserved status bits are zero.

## How to test

Assert reset low, release with `ena` high, and hold AB stable. Write CONTROL=`0x00`, COMMAND=`0x03`, FILTER=1, WINDOW=1000 (low `0xE8`, high `0x03`), then CONTROL=`0x05`. Wait for filter ready and one additional clock. Drive AB through 00, 01, 11, 10, 00 with each state held at least eight cycles for this setting. Pulse snapshot for one rising edge, read addresses 5 and 6; expected position is 4. Reverse sequence returns position to zero. CONTROL=`0x01` selects X1, `0x03` selects X2, and `0x05` selects X4 when written from disabled state. A direct 00->11 transition should set status bit 2 without changing position. FILTER=4 rejects a one-clock glitch. Use the testbench for automated checks.

## External hardware

For simulation, none. For eventual hardware use a compatible digital quadrature encoder or stimulus generator, suitable voltage-level translation where required, and a controller or logic analyzer to drive the configuration bus and read results. This is not a certified motion safety device. No fabrication or post-silicon testing is claimed.
