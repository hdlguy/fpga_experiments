// This design is used to test run-time access to the qspi configuration flash.
// The startup block is enabled in the AXI QSPI interface so that SCK is not specifically brought out.
// Also, the JTAG uart is enabled in the debug module so that the usb-uart is not consumed.
//
// QSPI access is implemented in C code derived from Xilinx example code.
//
module top (
    input   logic       clkin100,
    input   logic       rstn,
    output  logic[7:0]  led,
    inout   logic       qspi_io_io[3:0],
    inout   logic       qspi_ss_io
);
    
    logic           axi_aclk;
    logic           axi_aresetn;

    logic [11:0] regfile_addr;   
    logic regfile_clk;             
    logic [31:0] regfile_din;      
    logic [31:0] regfile_dout;    
    logic regfile_en;                
    logic regfile_rst;             
    logic [3:0] regfile_we;          

    logic[3:0] qspi_io_i;
    logic[3:0] qspi_io_o;
    logic[3:0] qspi_io_t;
    logic qspi_sck_i;
    logic qspi_sck_o;
    logic qspi_sck_t;
    logic qspi_ss_i;
    logic qspi_ss_o;    
    logic qspi_ss_t;
    
    logic startup_cfgclk;
    logic startup_cfgmclk;
    logic startup_eos;
    logic startup_preq;
    

    system system_i (
        //
        .resetn         (rstn),
        .clkin          (clkin100),
        //
        .axi_aclk       (axi_aclk),
        .axi_aresetn    (axi_aresetn),        
        //
        .regfile_addr   (regfile_addr),
        .regfile_clk    (regfile_clk), 
        .regfile_din    (regfile_din), 
        .regfile_dout   (regfile_dout),
        .regfile_en     (regfile_en),
        .regfile_rst    (regfile_rst), 
        .regfile_we     (regfile_we),
        //
        .qspi_io0_i     (qspi_io_i[0]),
        .qspi_io0_o     (qspi_io_o[0]),
        .qspi_io0_t     (qspi_io_t[0]),
        .qspi_io1_i     (qspi_io_i[1]),
        .qspi_io1_o     (qspi_io_o[1]),
        .qspi_io1_t     (qspi_io_t[1]),
        .qspi_io2_i     (qspi_io_i[2]),
        .qspi_io2_o     (qspi_io_o[2]),
        .qspi_io2_t     (qspi_io_t[2]),
        .qspi_io3_i     (qspi_io_i[3]),
        .qspi_io3_o     (qspi_io_o[3]),
        .qspi_io3_t     (qspi_io_t[3]),
        .qspi_ss_i      (qspi_ss_i),
        .qspi_ss_o      (qspi_ss_o),
        .qspi_ss_t      (qspi_ss_t),
        //
        .startup_cfgclk (startup_cfgclk),
        .startup_cfgmclk(startup_cfgmclk),
        .startup_eos    (startup_eos),
        .startup_preq   (startup_preq)                     
    );
    
    IOBUF qspi_io0_iobuf (.I(qspi_io_o[0]), .IO(qspi_io_io[0]), .O(qspi_io_i[0]), .T(qspi_io_t[0]));
    IOBUF qspi_io1_iobuf (.I(qspi_io_o[1]), .IO(qspi_io_io[1]), .O(qspi_io_i[1]), .T(qspi_io_t[1]));
    IOBUF qspi_io2_iobuf (.I(qspi_io_o[2]), .IO(qspi_io_io[2]), .O(qspi_io_i[2]), .T(qspi_io_t[2]));
    IOBUF qspi_io3_iobuf (.I(qspi_io_o[3]), .IO(qspi_io_io[3]), .O(qspi_io_i[3]), .T(qspi_io_t[3])); 
    IOBUF qspi_ss_iobuf  (.I(qspi_ss_o),    .IO(qspi_ss_io),    .O(qspi_ss_i),    .T(qspi_ss_t));    
    
    localparam logic[31:0] VERSION = 32'h00_01_02_03;
    localparam logic[31:0] ID      = 32'hDEADBEEF;
    localparam integer Naddr = 4;
    localparam integer Nregs = 2**Naddr;
    logic [Nregs-1:0][31:0] slv_reg, slv_read, slv_wr_pulse;
    
    // connect signals to register file
    assign slv_read[0] = VERSION;
    assign slv_read[1] = ID;
    assign led[3:0] = slv_reg[3][3:0];
    assign slv_read[Nregs-1:2] = slv_reg[Nregs-1:2];
    
    mem_regfile #(
        .Naddr      (Naddr)
    ) regfile_inst (
        .clk        (regfile_clk),
        .addr       (regfile_addr[Naddr+2-1:2]),
        .wr_data    (regfile_din),
        .rd_data    (regfile_dout),
        .en         (regfile_en),
        .rst        (regfile_rst),
        .we         (regfile_we),
        //
        .reg_val    (slv_reg),
        .pul_val    (slv_wr_pulse),
        .read_val   (slv_read)
    );

	
	logic[31:0] led_count=0;
	always_ff @(posedge axi_aclk) begin
	   led_count <= led_count + 1;
	   led[7:4] <= led_count[27:24];
	end
	
	top_ila ila_inst (.clk(axi_aclk), .probe0({qspi_io_i, qspi_io_o, qspi_io_t, qspi_ss_i, qspi_ss_o, qspi_ss_t, startup_cfgclk})); // 16

endmodule


