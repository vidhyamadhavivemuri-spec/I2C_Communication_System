

# I2C Master-Slave Communication

## Final Project Verification Summary



### 1. Project Overview



This project implements an I2C master-slave communication system

using Verilog HDL and verifies its electrical bus behaviour using

ngspice and the eSim library's 2N7002 MOSFET model.



The project includes:

- Digital I2C master and slave implementation.

- Open-drain SDA and SCL bus modelling.

- Address and data transmission.

- ACK and NACK verification.

- START and STOP condition verification.

- Analog bus simulation and rise-time analysis.



### 2. Digital Verification

The project contains 27 testbench files. The following table summarizes the major verification categories covered by the regression suite.



| Test | Verification | Result |

|---|---|---|

| Open-drain bus | LOW and released HIGH states | PASS |

| Clock divider | 50 MHz to 100 kHz | PASS |

| START generator | START condition generation | PASS |

| Address transmitter | MSB-first address transmission | PASS |

| Slave address receiver | Address decoding | PASS |

| Address ACK/NACK | Matching and wrong address | PASS |

| Data receiver | Reception of 0xA5 | PASS |

| Data transmitter | Transmission of 0xA5 | PASS |

| Data ACK | Slave acknowledgement | PASS |

| Slave core | Integrated address and data handling | PASS |

| STOP generator | STOP condition generation | PASS |

| Master controller | FSM sequencing and error handling | PASS |

| Timing generator | SCL high/low timing | PASS |

| Slave phase controller | Address and data phase sequencing | PASS |

| Top-level integration | Master-slave communication | PASS |

| Wrong-address test | Address NACK and error handling | PASS |

| Data NACK test | NACK detection and STOP completion | PASS |

| Back-to-back transactions | Consecutive data transfers | PASS |

| Bus conditions | START and STOP monitoring | PASS |

| Frequency verification | 100 kHz SCL frequency | PASS |



### 3. Analog Verification



Simulation configuration:



| Parameter | Value |

|---|---|

| Supply voltage | 3.3 V |

| Pull-up resistance | 4.7 kOhm |

| Bus capacitance | 100 pF per line |

| MOSFET | eSim library 2N7002 |

| Simulation tool | ngspice |

| I2C frequency | 100 kHz |



Measured results:



| Parameter | Result |

|---|---:|

| SDA LOW | 2.959 mV |

| SDA HIGH | 3.299 V |

| SCL LOW | 2.960 mV |

| SCL HIGH | 3.188 V |

| SDA rise time | 484.644 ns |

| SCL rise time | 441.431 ns |



Both SDA and SCL satisfy the 1 us Standard-mode rise-time limit.



### 4. Pull-up Resistance Analysis



Bus capacitance: 100 pF.



| Pull-up resistance | SDA rise time |

|---|---:|

| 2.2 kOhm | 206.600 ns |

| 4.7 kOhm | 441.433 ns |

| 10 kOhm | 939.235 ns |



Observation: Increasing pull-up resistance increases bus rise time.



### 5. Bus Capacitance Analysis



Pull-up resistance: 4.7 kOhm.



| Bus capacitance | SDA rise time |

|---|---:|

| 50 pF | 242.293 ns |

| 100 pF | 441.433 ns |

| 200 pF | 839.665 ns |

| 300 pF | 1,237.900 ns |



Observation: Increasing bus capacitance increases rise time.



The fine-grained threshold analysis found the 1 us crossing

between 240.2 pF and 240.3 pF for the selected model and circuit.



### 6. Protocol-Level Analog Verification



The analog bus waveform represents:

1. START

2. Address 0xA0

3. Address ACK

4. Data 0xA5

5. Data ACK

6. STOP



The analog simulation uses transition timings reconstructed from

the digital Verilog waveform. It is a separate analog simulation,

not an automatic mixed-signal co-simulation.



### 7. Simulation Tools



- Verilog HDL

- Icarus Verilog

- ngspice

- eSim 2N7002 MOSFET model

- Python

- NumPy

- Matplotlib



### 8. Conclusion



The digital I2C master-slave design passed its functional,

integration, negative-condition and timing tests.



The analog simulations demonstrated open-drain bus behaviour,

pull-up resistance effects, bus capacitance effects and SDA/SCL

rise-time characteristics.



The combined results provide digital protocol verification

and separate analog electrical verification of the I2C system.
