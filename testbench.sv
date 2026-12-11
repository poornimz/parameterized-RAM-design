`timescale 1ns / 1ps

module tb_ram;

  // Parameter definitions (overriding default width to 16 bits)
  parameter DATA_WIDTH = 16;
  parameter DEPTH = 1024;
  parameter ADDR_WIDTH = $clog2(DEPTH);

  // Testbench variables
  reg clk;
  reg rst;
  reg we;
  reg [ADDR_WIDTH-1:0] addr;
  reg [DATA_WIDTH-1:0] data_in;
  wire [DATA_WIDTH-1:0] data_out;

  // RAM Instantiation
  ram #(
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(DEPTH)
  ) dut (
    .clk(clk),
    .rst(rst),
    .we(we),
    .addr(addr),
    .data_in(data_in),
    .data_out(data_out)
  );

  // 100 MHz Clock Generation (10ns period -> #5 toggle)
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // --- Verification Tasks ---

  // 1. Reset Task
  task apply_reset;
    begin
      rst = 1;
      we = 0;
      addr = 0;
      data_in = 0;
      #20;
      rst = 0;
    end
  endtask

  // 2. Single Write Task
  task single_write;
    begin
      @(posedge clk);
      we = 1;
      addr = $urandom_range(0, DEPTH-1);
      data_in = $urandom_range(0, (1<<DATA_WIDTH)-1);
    end
  endtask

  // 3. Single Read Task (keeps the same address from single_write)
  task single_read;
    begin
      @(posedge clk);
      we = 0;
    end
  endtask

  // 4. Consecutive Write Task
  task write_consecutive(input integer count);
    begin
      addr = 0;
      repeat (count) begin
        @(posedge clk);
        we = 1;
        addr = addr + 1;
        data_in = data_in + 5;
      end
    end
  endtask

  // 5. Consecutive Read Task
  task read_consecutive(input integer count);
    begin
      addr = 0;
      repeat (count) begin
        @(posedge clk);
        we = 0;
        addr = addr + 1;
      end
    end
  endtask

  // 6. Back-to-Back Write and Read Task
  task write_read_back_to_back(input integer count);
    begin
      repeat (count) begin
        single_write();
        single_read();
      end
    end
  endtask

  // --- Main Test Execution & Waveform Dump ---
  initial begin
    // Required commands to generate the waveform file in EDA Playground
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_ram);

    // Run Test Cases
    apply_reset();
    
    single_write();
    single_read();
    @(posedge clk); // Wait 1 clock cycle

    write_consecutive(10);
    read_consecutive(10);
    @(posedge clk);

    write_read_back_to_back(10);

    #55;
    $finish;
  end

endmodule
