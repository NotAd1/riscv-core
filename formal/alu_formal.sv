
module alu_formal (
  input logic [31:0] a,
  input logic [31:0] b,
  input logic [3:0]  alu_op
);

  logic [31:0] result;


  alu DUT (
    .a(a),
    .b(b),
    .alu_op(alu_op),
    .result(result)
  );
  logic [32:0] diff;

  assign diff = {1'b0, a} - {1'b0, b};
// prop
  always_comb begin
    if(alu_op==0)
      assert(result-a==b);
    if(alu_op==1)
      assert(result+b==a);
    if(alu_op==2)
      assert(result == ~(~a | ~b));
    if(alu_op==3)
      assert(result == ~(~a & ~b));

    if(alu_op==4)
      assert ((result ^ b) == a);
      

    if(alu_op==5)
      assert(result == a * (32'd1 << b[4:0]));

    if(alu_op==6)
      assert (result == a / (32'd1 << b[4:0]));

    if(alu_op==7 && !a[31])
        assert (result == a >> b[4:0]);
       
    if(alu_op==7 && a[31])
       assert (result == ~((~a) >> b[4:0]));
    if(alu_op==8)
        assert (result == {31'd0, (a[31] != b[31]) ? a[31] : diff[32]});
    if(alu_op==9)
        assert (result == {31'd0, diff[32]}); 
   if(alu_op >9 && alu_op < 16)
      assert(result == 32'd0);
  end

endmodule
