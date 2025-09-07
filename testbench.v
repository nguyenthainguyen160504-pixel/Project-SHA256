module t_sha256_24bit_in();

// Declare input and output regs and wires
reg clk, rst, valid;
reg [23:0] msg_in;
wire [255:0] msg_out;
wire ready;
reg [255:0] expected [0:99]; // Mảng chứa 100 giá trị hash đúng
reg [23:0] inputs [0:99]; // Mảng chứa 100 đầu vào test
reg error;
integer i;

// Instantiate UUT
sha256_24bit_in UUT (clk, rst, valid, msg_in, msg_out, ready);

// Define clock
initial clk = 1'b0;
always #5 clk = ~clk;

// Khởi tạo dữ liệu test
initial begin
// Reset ban đầu
rst = 1'b1;

valid = 1'b0;
#11 rst = 1'b0;

// Gán 100 input + expected hash (giả sử bạn sẽ thay giá trị hash đúng nếu cần)
for (i = 0; i < 100; i = i + 1) begin
inputs[i] = $random;
expected[i] =
256'hDEADBEEF_DEADBEEF_DEADBEEF_DEADBEEF_DEADBEEF_DEADBEEF_DEADBEEF_DEADBEEF; // placeholder
end
end

// Gửi từng test case
initial begin
#20;
for (i = 0; i < 100; i = i + 1) begin
valid = 1;
msg_in = inputs[i];
wait (ready);
#10 valid = 0;

// Đợi SHA256 xử lý xong (giả định delay khoảng vài trăm ns)
#(640);
end

#1000;
$display("Testbench finished.");

$finish;
end

// Kiểm tra kết quả
always @(posedge clk) begin
if (ready && valid) begin
if (msg_out !== expected[i]) begin
$display("Test %0d FAILED: input=%h, expected=%h, got=%h", i, msg_in,
expected[i], msg_out);
error = 1;
end else begin
$display("Test %0d PASSED: input=%h", i, msg_in);
error = 0;
end
end
end

endmodule

module tb_mainloop ();

//declaring input and output regs and wires
reg [31:0] k,w_ml,a_in,b_in,c_in,d_in,e_in,f_in,g_in,h_in;
wire [31:0] a_out,b_out,c_out,d_out,e_out,f_out,g_out,h_out,s0,s1,t1,t2,ch,maj;
reg clk, rst;

//creating clock
initial clk=1'b0;
always @(clk) clk<= #5 ~clk;

//creating integer file descriptor for the output file
integer hashout;

//instatiating UUT
main_loop M1 (clk, rst, k,w_ml,a_in,b_in,c_in,d_in,e_in,f_in,g_in,h_in,
a_out,b_out,c_out,d_out,e_out,f_out,g_out,h_out);

//supplying test vectors
initial begin

rst = 1'b1;
#10 rst = 1'b0;
k = 32'hc67178f2;
w_ml = 32'h12b1edeb;
a_in = 32'hd39a2165; c_in = 32'hb85e2ce9; d_in = 32'hb6ae8fff; e_in = 32'hfb121210;
f_in = 32'h948d25b6; g_in = 32'h961f4894; h_in = 32'hb21bad3d; b_in= 32'h04d24d6c;
hashout = $fopen("hashout.txt");

$fstrobe(hashout,"%h %h %h %h %h %h %h %h",a_out,b_out,c_out,d_out,e_out,f_out,g_out,h_out);

end

//force end of simulation
initial begin
#30 $stop;
end

endmodule