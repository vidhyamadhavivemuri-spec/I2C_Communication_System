# SDA Bus Capacitance Limit Analysis

## Simulation configuration
- Supply voltage: 3.3 V
- Pull-up resistance: 4.7 kOhm
- MOSFET: eSim library 2N7002 model
- Rise-time measurement: 30% to 70% of 3.3 V
- I2C mode: Standard-mode (100 kHz)
- Maximum permitted rise time: 1 us

## Results

| Bus capacitance | Rise time | Result |
|---:|---:|---|
| 220 pF | 919.312 ns | PASS |
| 240 pF | 998.962 ns | PASS |
| 240.2 pF | 999.756 ns | PASS |
| 240.3 pF | 1000.150 ns | FAIL |
| 240.4 pF | 1000.550 ns | FAIL |
| 240.5 pF | 1000.950 ns | FAIL |
| 250 pF | 1038.780 ns | FAIL |
| 260 pF | 1078.600 ns | FAIL |
| 300 pF | 1237.900 ns | FAIL |

## Conclusion

For the simulated configuration, the rise-time limit is crossed
between 240.2 pF and 240.3 pF.

Linear interpolation estimates the boundary at approximately
240.26 pF. This is a simulation-specific estimate, not a universal
I2C capacitance limit.

The results demonstrate that bus capacitance directly affects
the SDA rising edge and can cause violation of the Standard-mode
rise-time requirement.
