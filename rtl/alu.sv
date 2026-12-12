module alu (
  input  logic [31:0] a, b,
  input  logic [3:0]  alu_op,
  output logic [31:0] result
);
 always_comb
    case (alu_op)
    4'd0: result =a+b;
    4'd1: result =a-b;
    4'd2: result =a&b;
    4'd3: result =a&b;
    4'd4: result =a&b;

endmodule