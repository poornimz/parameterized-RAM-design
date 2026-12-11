module ram #(
  parameter DATA_WIDTH = 16,
  parameter DEPTH = 1024,
  parameter ADDR_WIDTH = $clog2(DEPTH)
)(
  input wire clk,
  input wire rst,
  input wire we,
  input wire [ADDR_WIDTH-1:0] addr,
  input wire [DATA_WIDTH-1:0] data_in,
  output reg [DATA_WIDTH-1:0] data_out
);

  // Memory array declaration
  reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

  // Asynchronous reset, synchronous read/write
  always @(posedge clk or posedge rst) begin
    if (rst) begin
      data_out <= {DATA_WIDTH{1'b0}};
    end else begin
      if (we)
        mem[addr] <= data_in;
      else
        data_out <= mem[addr];
    end
  end

endmodule