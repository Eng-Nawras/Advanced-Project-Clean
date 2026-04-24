// D Flip-Flop (Generic, Parametrized)
module dff #(parameter n = 32) (
    input clk,
    input rst,
    input [n-1:0] d,
    output reg [n-1:0] q
);
    always @(posedge clk or negedge rst) begin
        if (~rst)
            q <= 0; // Set to zero 
        else
            q <= d;
    end
endmodule

/////////////////////////////////////////////////////////////////////////
// Unsigned Comparator
module unsigned_comparator (
    input [5:0] in_a,
    input [5:0] in_b,
    output equal,
    output greater,
    output less
);
    wire [5:0] xnor_ab;
    wire [5:0] gt_bits, lt_bits;

    // Equality Check
  xnor #(8)(xnor_ab[0], in_a[0], in_b[0]);
  xnor #(8) (xnor_ab[1], in_a[1], in_b[1]);
  xnor #(8) (xnor_ab[2], in_a[2], in_b[2]);
  xnor #(8) (xnor_ab[3], in_a[3], in_b[3]);
  xnor #(8) (xnor_ab[4], in_a[4], in_b[4]);
  xnor #(8) (xnor_ab[5], in_a[5], in_b[5]);

    and #(6) (equal, xnor_ab[0], xnor_ab[1], xnor_ab[2], xnor_ab[3], xnor_ab[4], xnor_ab[5]);

    // Greater Than Check
    wire [5:0] not_b;
    not #(3) (not_b[5], in_b[5]);
    not #(3) (not_b[4], in_b[4]);
    not #(3) (not_b[3], in_b[3]);
    not #(3) (not_b[2], in_b[2]);
    not #(3) (not_b[1], in_b[1]);
    not #(3) (not_b[0], in_b[0]);

    and #(6) (gt_bits[5], in_a[5], not_b[5]);
    and #(6) (gt_bits[4], xnor_ab[5], in_a[4], not_b[4]);
    and #(6) (gt_bits[3], xnor_ab[5], xnor_ab[4], in_a[3], not_b[3]);
    and #(6) (gt_bits[2], xnor_ab[5], xnor_ab[4], xnor_ab[3], in_a[2], not_b[2]);
    and #(6) (gt_bits[1], xnor_ab[5], xnor_ab[4], xnor_ab[3], xnor_ab[2], in_a[1], not_b[1]);
    and #(6) (gt_bits[0], xnor_ab[5], xnor_ab[4], xnor_ab[3], xnor_ab[2], xnor_ab[1], in_a[0], not_b[0]);

    or #(6) (greater, gt_bits[5], gt_bits[4], gt_bits[3], gt_bits[2], gt_bits[1], gt_bits[0]);

    // Smaller Than Check
    wire [5:0] not_a;
    not #(3) (not_a[5], in_a[5]);
    not #(3) (not_a[4], in_a[4]);
    not #(3) (not_a[3], in_a[3]);
    not #(3) (not_a[2], in_a[2]);
    not #(3) (not_a[1], in_a[1]);
    not #(3) (not_a[0], in_a[0]);

    and #(6) (lt_bits[5], not_a[5], in_b[5]);
    and #(6) (lt_bits[4], xnor_ab[5], not_a[4], in_b[4]);
    and #(6) (lt_bits[3], xnor_ab[5], xnor_ab[4], not_a[3], in_b[3]);
    and #(6) (lt_bits[2], xnor_ab[5], xnor_ab[4], xnor_ab[3], not_a[2], in_b[2]);
    and #(6) (lt_bits[1], xnor_ab[5], xnor_ab[4], xnor_ab[3], xnor_ab[2], not_a[1], in_b[1]);
    and #(6) (lt_bits[0], xnor_ab[5], xnor_ab[4], xnor_ab[3], xnor_ab[2], xnor_ab[1], not_a[0], in_b[0]);

    or #(6) (less, lt_bits[5], lt_bits[4], lt_bits[3], lt_bits[2], lt_bits[1], lt_bits[0]);
endmodule

/////////////////////////////////////////////////////////////////////////
// Signed Comparator
module signed_comparator (
    input [5:0] in_a,
    input [5:0] in_b,
    output equal,
    output greater,
    output less
);
    wire msb_a = in_a[5];
    wire msb_b = in_b[5];

    wire unsigned_equal, unsigned_greater, unsigned_less;

    // Unsigned Comparison for Remaining Bits
    unsigned_comparator ucomp (
        .in_a(in_a[4:0]),
        .in_b(in_b[4:0]),
        .equal(unsigned_equal),
        .greater(unsigned_greater),
        .less(unsigned_less)
    );

    // Signed Comparison Logic
    wire msb_equal, msb_a_gt, msb_b_gt;
  xnor #(8) (msb_equal, msb_a, msb_b);
    and #(6) (msb_a_gt, ~msb_a, msb_b);
    and #(6) (msb_b_gt, msb_a, ~msb_b);

    // Equals
    and #(6) (equal, msb_equal, unsigned_equal);

    // Greater
    wire gt_unsigned_and_equal;
    and #(6) (gt_unsigned_and_equal, msb_equal, unsigned_greater);
    or #(6) (greater, msb_a_gt, gt_unsigned_and_equal);

    // Smaller
    wire lt_unsigned_and_equal;
    and #(6) (lt_unsigned_and_equal, msb_equal, unsigned_less);
    or #(6) (less, msb_b_gt, lt_unsigned_and_equal);
endmodule

/////////////////////////////////////////////////////////////////////////
// Comparator Module (Top-Level)
module comparator (
    input clk,
    input rst,
    input [5:0] input_a,
    input [5:0] input_b,
    input select,
    output equal,
    output greater,
    output less
);

    // Registered Inputs
    wire [5:0] reg_input_a, reg_input_b;
    wire reg_select;

    // Registered Outputs
    wire reg_equal, reg_greater, reg_less;

    // D Flip-Flops for Inputs
  dff dff_input_a (.clk(clk), .rst(rst), .d(input_a), .q(reg_input_a));
  dff dff_input_b (.clk(clk), .rst(rst), .d(input_b), .q(reg_input_b));
  dff dff_select (.clk(clk), .rst(rst), .d(select), .q(reg_select));

    // Comparator Outputs (Unsigned & Signed)
    wire unsigned_equal, unsigned_greater, unsigned_less;
    wire signed_equal, signed_greater, signed_less;

    // Unsigned Comparator Instance
    unsigned_comparator ucomp (
        .in_a(reg_input_a),
        .in_b(reg_input_b),
        .equal(unsigned_equal),
        .greater(unsigned_greater),
        .less(unsigned_less)
    );

    // Signed Comparator Instance
    signed_comparator scomp (
        .in_a(reg_input_a),
        .in_b(reg_input_b),
        .equal(signed_equal),
        .greater(signed_greater),
        .less(signed_less)
    );

    // Selection Logic for Outputs (Gate-Level)
    wire not_select, temp_equal, temp_greater, temp_less;
    not #(3) (not_select, reg_select);

    // Equals Output
    wire unsigned_eq_and_not_select, signed_eq_and_select;
    and #(6) (unsigned_eq_and_not_select, unsigned_equal, not_select);
    and #(6) (signed_eq_and_select, signed_equal, reg_select);
    or #(6) (temp_equal, unsigned_eq_and_not_select, signed_eq_and_select);

    // Greater Output
    wire unsigned_gt_and_not_select, signed_gt_and_select;
    and #(6) (unsigned_gt_and_not_select, unsigned_greater, not_select);
    and #(6) (signed_gt_and_select, signed_greater, reg_select);
    or #(6) (temp_greater, unsigned_gt_and_not_select, signed_gt_and_select);

    // Smaller Output
    wire unsigned_lt_and_not_select, signed_lt_and_select;
    and #(6) (unsigned_lt_and_not_select, unsigned_less, not_select);
    and #(6) (signed_lt_and_select, signed_less, reg_select);
    or #(6) (temp_less, unsigned_lt_and_not_select, signed_lt_and_select);

    // D Flip-Flops for Outputs
  dff dff_equal (.clk(clk), .rst(rst), .d(temp_equal), .q(reg_equal));
  dff dff_greater (.clk(clk), .rst(rst), .d(temp_greater), .q(reg_greater));
  dff dff_less (.clk(clk), .rst(rst), .d(temp_less), .q(reg_less));

    // Final Output Assignments
    assign equal = reg_equal;
    assign greater = reg_greater;
    assign less = reg_less;

endmodule