# Initial verification vectors

All values are signed Q3.12 (real value = integer / 4096). Allow fixed-point rounding error and test each precision setting.

## Rotation mode

| Amplitude | Angle | Expected X (A cos θ) | Expected Y (A sin θ) |
|---:|---:|---:|---:|
| 1.0 | 0.0 | 1.0 | 0.0 |
| 1.0 | 0.5236 | 0.8660 | 0.5000 |
| 1.0 | 0.7854 | 0.7071 | 0.7071 |
| 0.5 | -0.5236 | 0.4330 | -0.2500 |

## Vectoring mode

| X | Y | Expected magnitude | Expected angle |
|---:|---:|---:|---:|
| 1.0 | 0.0 | 1.0 | 0.0 |
| 0.0 | 1.0 | 1.0 | 1.5708 |
| 0.6 | 0.8 | 1.0 | 0.9273 |
| 0.8 | 0.6 | 1.0 | 0.6435 |

These are intended checks, not yet passing simulation results. The initial vectoring implementation assumes x is non-negative; quadrant correction is a planned enhancement.
