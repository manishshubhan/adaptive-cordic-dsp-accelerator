# Adaptive-Precision CORDIC DSP Co-Processor

This project implements an iterative CORDIC arithmetic engine with selectable 8-, 12-, or 16-step operation. A shared shift/add/subtract datapath supports rotation (sine/cosine) and vectoring (magnitude/angle). Inputs and outputs use signed Q3.12 fixed-point values. The initial design targets angles within the CORDIC convergence interval of approximately ±1.743 radians.

## How to test

Load a 32-bit input word serially, configure mode and precision, pulse start, wait for done, and shift out the 32-bit result. See the repository README for the exact pin protocol.

## External hardware

None.
