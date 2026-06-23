# Core-Local Interrupt Controller (CLIC) for SRV32 Processor

This repository contains the implementation of a Core-Local Interrupt Controller (CLIC) designed for the SRV32 RISC-V processor. The project was completed as part of a research internship at IIIT Delhi.

## Project Structure

- **`docs/`**: Contains presentations and reports detailing the CLIC design and architecture.
- **`assembly/`**: Contains assembly code and test files used to verify the interrupt controller behavior.
- **`core_with_uart_i2c/`**: Main Vivado project containing the integrated SRV32 core, CLIC, UART, and I2C wrappers.
- **`Uart_wrapper/`**: Vivado project for the UART communication wrapper.
- **`I2c_wrapper/`**: Vivado project for the I2C communication wrapper.

## Running the Project

The Vivado project files (`*.xpr`) are included in their respective directories. You can open these projects directly in Xilinx Vivado to run synthesis, implementation, and simulations.

1. Open Xilinx Vivado.
2. Select **Open Project** and navigate to `core_with_uart_i2c/core_with_uart_i2c.xpr`.
3. You can inspect the source files, testbenches, and run simulations directly from the Vivado interface.

## Acknowledgements

The RISC-V core used in this project is based on the **[srv32](https://github.com/sysprog21/srv32)** open-source RV32IM processor core. The original source files (`riscv.v`, `opcode.vh`, etc.) are integrated within the Vivado projects alongside the custom CLIC implementation.

Special thanks to IIIT Delhi for the research internship opportunity and guidance.
