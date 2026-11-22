

\# I2C Protocol-Level Analog Verification Report



\## 1. Objective



To verify the analog electrical behaviour of an I2C bus during a

complete master-slave transaction using open-drain NMOS drivers,

pull-up resistors and bus capacitances.



\## 2. Simulation Configuration



| Parameter | Value |

|---|---|

| Supply voltage | 3.3 V |

| Pull-up resistance | 4.7 kOhm |

| SDA capacitance | 100 pF |

| SCL capacitance | 100 pF |

| MOSFET model | eSim library 2N7002 |

| Simulation tool | ngspice |

| I2C clock frequency | 100 kHz |

| Transaction data | 0xA5 |

| Slave address | 0x50 |



\## 3. Protocol Sequence



1\. START condition

2\. Address and write bit: 0xA0

3\. Address ACK

4\. Data transmission: 0xA5

5\. Data ACK

6\. STOP condition



\## 4. Measured Electrical Results



| Parameter | Measured value |

|---|---:|

| SDA LOW voltage | 2.959 mV |

| SDA HIGH voltage | 3.299 V |

| SCL LOW voltage | 2.960 mV |

| SCL HIGH voltage | 3.188 V |

| SDA rise time (30%-70%) | 484.644 ns |

| SCL rise time (30%-70%) | 441.431 ns |



The Standard-mode I2C rise-time limit is 1 us.

Both measured rise times satisfy this requirement.



\## 5. Waveform Observations



\- SDA and SCL are pulled LOW by their respective NMOS drivers.

\- Pull-up resistors restore the bus voltage when the drivers are OFF.

\- START and STOP conditions are represented in the analog waveform.

\- Address and data transmission phases are visible.

\- The slave ACK phases are represented by SDA LOW.

\- Both bus lines return to approximately 3.3 V after STOP.



\## 6. Generated Simulation Artifacts



\- i2c\_protocol\_bus\_waveforms.txt

\- i2c\_annotated\_protocol\_waveforms.png

\- i2c\_gate\_control.png

\- i2c\_protocol\_bus.log



\## 7. Conclusion



The protocol-level analog bus model successfully demonstrates

open-drain SDA and SCL behaviour using the eSim library's 2N7002

MOSFET model.



Both bus lines satisfy the Standard-mode rise-time requirement

under the selected simulation conditions.



The analog waveforms were reconstructed using transition timings

obtained from the digital Verilog simulation. This experiment

therefore provides separate digital protocol verification and

analog electrical-behaviour verification.



