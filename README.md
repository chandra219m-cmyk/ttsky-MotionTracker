# CRMPT — Phase B implementation package

Status: initial RTL and testbench authored. Phase A stopped after repository creation; baseline GDSII not generated. No live GitHub changes, no tile purchase, no new GDS yet. Source code is a new implementation of the planned feature set, not a modified copy of the reference RTL. Reference: https://github.com/jakedrew/ttsky-verilog-qei. Preserve upstream attribution/license if you reuse original code or retain original repository history.

## Vivado
1. Extract ZIP. Add all five files in src/ as Design Sources (Verilog). Set tt_um_motion_tracker as design top.
2. Add tb/tb_motion_tracker.sv as Simulation Sources (SystemVerilog). Set tb_motion_tracker as simulation top. Do not add test/tb.v or test/test.py to Vivado.
3. Run Behavioral Simulation; Tcl `run all`. Expected `ALL CRMPT CHECKS PASSED: 31` (check count derived from test calls; actual run not performed). If failure, save log and waveform rather than suppressing assertion. For waveforms add DUT/core/u_decoder/position, direction, error_sticky, error_pulse; DUT/core/u_filter/filtered_ab, ready; DUT/core/u_speed/speed, speed_valid; ui_in and uo_out. Names can be explored in simulator scopes.
4. Optional Vivado synthesis and `report_utilization -hierarchical`. FPGA resource use does not guarantee SKY130 fit.

## RTL reading guide
- input_filter.v: first always block implements two synchronizer stages. Second implements warmup, pair qualification and ready. Nonblocking assignments update flip-flops together at clock edges.
- quadrature_decoder.v: combinational case is a truth table of legal transitions. valid_step is a combinational event qualified by arm/enable. count_step selects X1/X2/X4. Sequential block remembers prior AB and updates modulo position, last direction and sticky/pulse error.
- speed_meter.v: elapsed counts clock cycles; events counts valid transitions, including the final cycle. At the end of the window publish result and restart. This is independent of X1/X2/X4.
- motion_tracker.v: configuration registers, command pulses, module interconnect, coherent snapshots, read mux. Only disabled configuration writes are accepted (except enable control). The snapshots are separate storage, not live low/high bytes.
- tt_um_motion_tracker.v: standard Tiny Tapeout wrapper; packs encoder inputs, address, write and snapshot control. Bidirectional pins are input-only.

## Testbench reading guide
- DUT is the hardware under test; clock generator uses #50 for a 100 ns period. Tasks drive inputs on falling edge, sample after rising edge, and read bus after settling. No testbench constructs are synthesized.
- setup disables and clears the DUT, configures mode/filter/window, enables and allows startup. forward_cycle and reverse_cycle create four legal Gray-code transitions. expect_pos triggers a snapshot and compares reconstructed 16-bit result. check calls $fatal on mismatch, not just a visual waveform.
- Integrated tests cover modes, direction, invalid transition/recovery, underflow/wrap, glitch filtering including threshold length, write protection, snapshots, speed in X1, idle speed, disable, rearm and reset. Not exhaustive (all 16 transitions independently, all filter/window combinations, CDC/physical timing are still pending).
- test/test.py is a Cocotb 2.x pin-only regression; test/tb.v is the CI wrapper for RTL and functional gate-level simulation (power ports assume standard SKY130 template netlist).

## GitHub after Vivado passes
- Preserve baseline in a branch/tag; use your own current SKY template repository or a separate branch. Upload five src/*.v files, info.yaml (replace author placeholder), docs/info.md and test/tb.v and test/test.py. Keep original template workflows, LICENSE, requirements and config; remove/exclude old example design and old QEI sources from source lists. Never include SV testbench in ASIC synthesis.
- In existing test/Makefile change PROJECT_SOURCES to: input_filter.v quadrature_decoder.v speed_meter.v motion_tracker.v tt_um_motion_tracker.v. Retain gate-level rules and Cocotb module variable from template; ensure Cocotb 2.x installed (Timer/Clock unit= API). In src/config.json set CLOCK_PERIOD to 100 and CLOCK_PORT to clk (retain remaining template settings). Review info.yaml schema version against actual template. Template/workflow tags have not been verified for 26e here; do not invent tag names. Enable Pages with GitHub Actions if viewer requires it. Run test, gds, docs on same commit. Do not purchase or submit to shuttle.
- Download actual GDS and reports, verify STA, DRC/LVS, prechecks, gate-level regression, area and warnings. 1x1 is a target only. If area fails, optimize snapshot/window counters or use a larger virtual tile for GDS-only learning. Archive actual results, not assumed values.

## Validation status
Python syntax checked with py_compile. No Verilog simulator or synthesis tool available in authoring environment; no RTL simulation or GDS build executed. First Vivado run is required. No claim of single-tile fit, full CDC correctness or tapeout readiness. 10 MHz, 16-bit window and speed, 4-bit filter length, snapshot pin allocation and control bit encoding are chosen engineering defaults. See docs/info.md for register behavior.
