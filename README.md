# Parameterized RAM Design & Verification Testbench

A Verilog implementation of a parameterized Synchronous Read/Write RAM with an asynchronous reset, verified across six test scenarios using a task-driven testbench in **EDA Playground**.

## Design Overview (`design.sv`)

The `ram` module uses Verilog parameters so memory dimensions can be adjusted at instantiation without modifying the RTL logic:

| Parameter | Default | Description |
| :--- | :--- | :--- |
| `DATA_WIDTH` | `16` | Width of each memory word in bits (can be scaled to `8`, `16`, `32`, etc.) |
| `DEPTH` | `1024` | Total number of memory locations (can be scaled to `1024`, `2048`, etc.) |
| `ADDR_WIDTH` | `$clog2(DEPTH)` | Automatically calculated address bus width |

### Ports
* `clk` (input): Clock signal (`#5` half-period = `10ns` period = `100 MHz` in testbench).
* `rst` (input): Active-high asynchronous reset; clears `data_out` to `0`.
* `we` (input): Write enable (`1` = write operation, `0` = read operation).
* `addr` (input): Memory address bus (`[ADDR_WIDTH-1:0]`).
* `data_in` (input): Write data bus (`[DATA_WIDTH-1:0]`).
* `data_out` (output): Registered read data bus (`[DATA_WIDTH-1:0]`).

---

## Verification Test Cases (`testbench.sv`)

The testbench (`tb_ram`) organizes stimulus into modular tasks and dumps waveform data via `$dumpfile("dump.vcd")` and `$dumpvars(0, tb_ram)`:

1. **Reset (`apply_reset`)**: Asserts `rst = 1` for `20ns` and verifies `data_out` is driven to `0` asynchronously before deasserting `rst = 0`.
2. **Single Write (`single_write`)**: Waits for `posedge clk`, drives `we = 1`, and applies a random `addr` and `data_in`.
3. **Single Read (`single_read`)**: Waits for `posedge clk`, drives `we = 0` using the same address as the preceding write, and checks that `data_out` returns the written value.
4. **Consecutive Write (`write_consecutive`)**: Starts at address `0` and loops `count` times (`10` by default), incrementing `addr` by `1` and `data_in` by `5` on each write cycle.
5. **Consecutive Read (`read_consecutive`)**: Starts at address `0` and loops `count` times (`10` by default), driving `we = 0` and incrementing `addr` by `1` to read back sequential locations.
6. **Back-to-Back Write & Read (`write_read_back_to_back`)**: Repeats a single write immediately followed by a single read for `count` iterations (`10` by default).

---

## Running on EDA Playground

1. Paste the RAM module into **`design.sv`** and the testbench module into **`testbench.sv`**.
2. Set the language to **SystemVerilog/Verilog** and pick a simulator such as **Icarus Verilog** or **Aldec Riviera-PRO**.
3. Check **Open EPWave after run** so the waveform viewer launches automatically.
4. Click **Run**, add `clk`, `rst`, `we`, `addr`, `data_in`, and `data_out` in EPWave, and set signal radix to **Unsigned Decimal** if you want decimal values instead of hex.

---

## Project Structure

```text
.
├── design.sv      # Parameterized RAM RTL module
├── testbench.sv   # Verification testbench with 6 tasks and VCD dump
└── README.md      # Project documentation
