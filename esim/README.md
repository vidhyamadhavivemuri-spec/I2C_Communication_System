# eSim 2.6 Analog Simulation

## Project Files

- I2C_Communication_System.kicad_sch - Circuit schematic.
- I2C_Communication_System.proj - eSim project configuration.
- MOSFET_2N7002.lib - Level-1 NMOS model for the three 2N7002 devices.

## Requirements

- eSim 2.6
- ngspice
- KiCad tools configured with eSim

## Simulation Procedure

1. Launch eSim 2.6.
2. Open the supplied I2C schematic.
3. Open the Model Editor and verify that the MOSFET model library is available.
4. Confirm that all three MOSFET devices use the model name 2N7002.
5. Configure transient analysis:
   - Start time: 0 s
   - Time step: 0.1 us
   - Stop time: 120 us
6. Generate the SPICE netlist.
7. Run transient simulation and inspect the SDA and SCL waveforms.

## Model Integration

The generated SPICE netlist should contain the following directive:

.include MOSFET_2N7002.lib

It should also contain three MOSFET instances referencing 2N7002.

Keep the model library in the same directory as the generated SPICE netlist so that the relative include path resolves.

## Reproducibility Note

The repository also contains separate ngspice simulations for pull-up resistance, bus capacitance, rise-time and protocol-level waveform analysis.

The protocol-level analog control waveforms are reconstructed from digital simulation results. This project does not use direct mixed-signal co-simulation.
