# Adaptive-Precision CORDIC DSP Co-Processor

A compact, iterative fixed-point CORDIC accelerator designed as a Tiny Tapeout-style RTL project. It reuses one shift/add/subtract datapath for two modes:

- **Rotation:** `x_in` is a signed Q3.12 amplitude and `y_in` is a signed Q3.12 angle in radians. Outputs are amplitude × cosine and amplitude × sine.
- **Vectoring:** `x_in` and `y_in` are signed Q3.12 vector coordinates. Outputs are vector magnitude and `atan2(y,x)` angle.

The precision selector requests 8, 12, or 16 micro-rotations. More iterations generally improve numerical precision at the cost of additional cycles.

## Important design scope

- Interface format: signed 16-bit Q3.12.
- Internal datapath: signed 20-bit Q4.16.
- Angle convergence is limited to approximately ±1.743 radians. No quadrant pre-rotation is implemented in this first revision.
- The Tiny Tapeout wrapper uses a serial 32-bit input and serial 32-bit output to fit the small pin budget.
- This is an RTL starter, not a claim of completed synthesis, DRC, LVS, timing closure, or fabrication readiness.

## Serial pin protocol

1. Shift 32 bits into the input register, MSB first, by holding `ui_in[1]=1`; place each bit on `ui_in[0]`.
2. Set `ui_in[3]` to the mode and `ui_in[5:4]` to the iteration selection.
3. Pulse `ui_in[2]` for one clock to start. `ui_in[2]` must be low while the core is busy.
4. Wait for `uo_out[1]` (`done`) to pulse. `uo_out[2]` indicates busy.
5. Read 32 result bits MSB first from `uo_out[0]`, pulsing `ui_in[6]` to advance the output shift register.

Precision encoding: `00` = 8 iterations, `01` = 12 iterations, `10` or `11` = 16 iterations.

## Repository layout

- `src/cordic_core.v`: iterative CORDIC engine.
- `src/tt_um_adaptive_cordic.v`: Tiny Tapeout top-level wrapper.
- `info.yaml`: project metadata and pinout.
- `docs/info.md`: short project description.
- `test/`: verification starter.

## Next validation steps

1. Run RTL simulation and compare against a fixed-point software model.
2. Check reset, start/busy/done sequencing and serial protocol.
3. Run the official Tiny Tapeout build flow for the selected shuttle/PDK.
4. Inspect synthesis area, timing, DRC and LVS reports before claiming physical readiness.
