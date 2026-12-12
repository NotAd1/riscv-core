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
    4'd3: result =a|b;
    4'd4: result =a^b;
    4'd5: result =a<<b[4:0];
    4'd6: result =a>>b[4:0];
    4'd7: result = $signed(a) >>> b[4:0];
    4'd8: result = ($signed(a) < $signed(b) ) ? 32'd1:32'd0;
    4'd9: result =( a < b ) ? 32'd1 : 32'd0 ;
    default: 32'd0;
    endcase



    

endmodule