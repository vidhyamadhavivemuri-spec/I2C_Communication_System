# I2C Dual SDA-SCL Analog Bus Verification

## Simulation configuration
- Supply voltage: 3.3 V
- Pull-up resistance: 4.7 kOhm per line
- Bus capacitance: 100 pF per line
- MOSFET: eSim library 2N7002 model
- Simulation tool: ngspice
- I2C Standard-mode rise-time limit: 1 us

## Measured results

| Parameter | SDA | SCL |
|---|---:|---:|
| LOW voltage | 2.960 mV | 2.960 mV |
| HIGH voltage | 3.300 V | 3.298 V |
| Rise time (30%-70%) | 441.431 ns | 441.419 ns |

## Observations

1. Both NMOS transistors successfully pull their respective bus
   lines close to ground.
2. When the NMOS is switched OFF, the pull-up resistor restores
   the bus voltage toward 3.3 V.
3. Both lines satisfy the 1 us Standard-mode rise-time limit.
4. The small difference between SDA and SCL measurements is
   attributable to their different switching times and measurement
   points.

## Conclusion

The independent SDA and SCL open-drain analog circuits were
successfully simulated. Their LOW levels, released HIGH levels,
and 30%-70% rising times were verified.

This experiment validates the electrical behavior of the two
individual bus lines. It is not yet a complete protocol-level
analog simulation of an I2C transaction.
