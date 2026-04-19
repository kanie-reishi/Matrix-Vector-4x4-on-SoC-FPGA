# SoC Matrix Mul 4x4 x4

This is a mimic project that helps me learn about professional IC core design and demonstrates how to easily interact with the AXI4 bus.

## Overview

This project implements a 4x4 matrix multiplication core integrated with an AXI4 (Lite) interface. The goal is to provide a hands-on learning experience on building custom System-on-Chip (SoC) components, designing robust RTL, and successfully bridging custom hardware logic with standard AMBA AXI bus protocols.

## Directory Structure

- **`rtl/`**: Contains the Verilog source code for the raw hardware mechanics (e.g., Arbiter, Controller, Matrix memory bank, and Multiplier core).
- **`tb/`**: Simulation and Testbench files to verify the functional correctness of the IC component before synthesis.
- **`vivado/`**: Holds the Xilinx Vivado project files, Block Designs, and AXI IP packaging metadata.
- **`Code_C/`**: C/C++ bare-metal driver software intended to run on a host processor (such as a Zynq ARM processor or MicroBlaze) to communicate with the hardware core over AXI.
- **`image/`**: Contains any architectural diagrams and image collateral.

## Features

- **Custom Hardware Core**: Synthesizable, professional-grade 4x4 matrix multiplier logic.
- **AXI4 Compatibility**: Ready to drop directly into a typical Vivado block design and interface seamlessly with a processor memory map.
- **Modular RTL**: Broken out into logical blocks like Controller, Arbiter, and Memory components for readability and expandability.
