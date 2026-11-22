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
- `analog/simulation/` - SPICE netlists and plotting script
- `analog/results/` - Simulation results, reports and plots
- `verification_summary.md` - Digital verification summary

## Tools Used

- Verilog HDL
- Icarus Verilog
- eSim
- ngspice
- Python
- Matplotlib

## Digital Verification

The project contains 27 testbenches.

**Latest regression result: 27 passed, 0 failed.**

The tests cover master-slave communication, address matching, data transfer, ACK/NACK handling, timing, START/STOP conditions and error handling.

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
