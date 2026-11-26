# I2C Master-Slave Communication with Open-Drain Bus Modelling

## Overview

This project implements an I2C master-slave communication system using Verilog HDL. It combines digital protocol verification with separate analog simulations of the open-drain communication bus.

## Features

- 7-bit slave addressing
- 8-bit data transmission
- START and STOP condition generation
- Address and data ACK/NACK handling
- 100 kHz Standard-mode timing
- Open-drain SDA and SCL modelling
- Pull-up resistance and bus capacitance analysis
- Analog waveform analysis using ngspice

## Project Structure

- `rtl/` - Verilog design modules
- `sim/` - Verilog testbenches
- `sim/regression_probe/` - Generated regression executables and logs
- `analog/simulation/` - SPICE netlists and plotting script
- `analog/results/` - Simulation results, reports and plots
- `esim/` - eSim schematic, project file and MOSFET model
- `run_regression.ps1` - Automated digital regression script
- `verification_summary.md` - Digital verification and analog analysis summary

## Tools Used

- Verilog HDL
- Icarus Verilog 14.0
- eSim 2.6
- ngspice
- Python
- Matplotlib

## Digital Verification

The project contains 27 Verilog testbenches.

**Latest regression result: 27 passed, 0 failed.**

The tests cover:
- Clock divider and frequency generation
- Master and slave controller operation
- Address transmission and reception
- Data transmission and reception
- ACK/NACK handling
- START and STOP conditions
- SCL edge generation and timing
- Back-to-back transactions
- Bus conditions and integration scenarios

### Running the Regression Tests

The automated regression script is provided as `run_regression.ps1`.

**Prerequisites:**
- Windows PowerShell
- Icarus Verilog compiler (`iverilog.exe`)
- Icarus Verilog runtime (`vvp.exe`)

The script uses the default eSim installation paths for Icarus Verilog. If Icarus Verilog is installed elsewhere, update the executable paths at the beginning of `run_regression.ps1`.

From the project root directory, execute:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\run_regression.ps1"
```

The script:
1. Compiles each testbench with the RTL modules.
2. Runs the compiled simulation.
3. Checks compilation errors, simulation exit codes and failure messages.
4. Reports individual test results.
5. Displays the final regression summary.

Generated simulation executables and individual logs are stored in `sim/regression_probe/`.

### Latest Regression Results

| Metric | Result |
|---|---:|
| Total testbenches | 27 |
| Passed | 27 |
| Failed | 0 |
| Pass rate | 100% |

## Analog Verification

The analog simulations use the eSim library's 2N7002 MOSFET model to investigate open-drain SDA and SCL behaviour.

The analysis includes:
- Pull-up resistor variation
- Bus capacitance variation
- Rise-time measurements
- Protocol-level bus waveforms

The protocol-level analog simulation uses separately generated control waveforms; it is not direct mixed-signal co-simulation with the Verilog RTL.

## Project Status

Digital verification and analog bus simulations completed.