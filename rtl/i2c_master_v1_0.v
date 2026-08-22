
`timescale 1 ns / 1 ps

module i2c_master_v1_0 #(
    // Users to add parameters here

    // User parameters ends
    // Do not modify the parameters beyond this line


    // Parameters of Axi Slave Bus Interface S00_AXI
    parameter integer C_S00_AXI_DATA_WIDTH = 32,
    parameter integer C_S00_AXI_ADDR_WIDTH = 5
) (
    // Users to add ports here
    output wire scl,
    inout  wire sda,
    output wire intr,
    // User ports ends
    // Do not modify the ports beyond this line


    // Ports of Axi Slave Bus Interface S00_AXI
    input wire s00_axi_aclk,
    input wire s00_axi_aresetn,
    input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_awaddr,
    input wire [2 : 0] s00_axi_awprot,
    input wire s00_axi_awvalid,
    output wire s00_axi_awready,
    input wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_wdata,
    input wire [(C_S00_AXI_DATA_WIDTH/8)-1 : 0] s00_axi_wstrb,
    input wire s00_axi_wvalid,
    output wire s00_axi_wready,
    output wire [1 : 0] s00_axi_bresp,
    output wire s00_axi_bvalid,
    input wire s00_axi_bready,
    input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_araddr,
    input wire [2 : 0] s00_axi_arprot,
    input wire s00_axi_arvalid,
    output wire s00_axi_arready,
    output wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_rdata,
    output wire [1 : 0] s00_axi_rresp,
    output wire s00_axi_rvalid,
    input wire s00_axi_rready
);
    wire        start;
    wire [ 1:0] dataNum;
    wire [ 6:0] addr;
    wire        is_read;
    wire [31:0] tdr;
    wire [31:0] rdr;
    wire        tr_busy;
    wire        tr_done;
    wire        intr_en;

    wire        cmd_start;
    wire        cmd_write;
    wire        cmd_read;
    wire        cmd_stop;
    wire [ 7:0] tx_data;
    wire [ 7:0] rx_data;
    wire        ack_in;
    wire        ack_out;
    wire        busy;
    wire        done;

    // Instantiation of Axi Bus Interface S00_AXI
    i2c_master_v1_0_S00_AXI #(
        .C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
        .C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
    ) i2c_master_v1_0_S00_AXI_inst (
        .start        (start),
        .dataNum      (dataNum),
        .addr         (addr),
        .is_read      (is_read),
        .tdr          (tdr),
        .rdr          (rdr),
        .tr_busy      (tr_busy),
        .tr_done      (tr_done),
        .intr_en      (intr_en),
        .S_AXI_ACLK   (s00_axi_aclk),
        .S_AXI_ARESETN(s00_axi_aresetn),
        .S_AXI_AWADDR (s00_axi_awaddr),
        .S_AXI_AWPROT (s00_axi_awprot),
        .S_AXI_AWVALID(s00_axi_awvalid),
        .S_AXI_AWREADY(s00_axi_awready),
        .S_AXI_WDATA  (s00_axi_wdata),
        .S_AXI_WSTRB  (s00_axi_wstrb),
        .S_AXI_WVALID (s00_axi_wvalid),
        .S_AXI_WREADY (s00_axi_wready),
        .S_AXI_BRESP  (s00_axi_bresp),
        .S_AXI_BVALID (s00_axi_bvalid),
        .S_AXI_BREADY (s00_axi_bready),
        .S_AXI_ARADDR (s00_axi_araddr),
        .S_AXI_ARPROT (s00_axi_arprot),
        .S_AXI_ARVALID(s00_axi_arvalid),
        .S_AXI_ARREADY(s00_axi_arready),
        .S_AXI_RDATA  (s00_axi_rdata),
        .S_AXI_RRESP  (s00_axi_rresp),
        .S_AXI_RVALID (s00_axi_rvalid),
        .S_AXI_RREADY (s00_axi_rready)
    );

    // Add user logic here

    I2C_Transaction U_I2C_Transaction (
        .clk      (s00_axi_aclk),
        .rst_n    (s00_axi_aresetn),
        .start    (start),
        .addr     (addr),
        .is_read  (is_read),
        .dataNum  (dataNum),
        .tdr      (tdr),
        .rdr      (rdr),
        .tr_done  (tr_done),
        .tr_busy  (tr_busy),
        .cmd_start(cmd_start),
        .cmd_stop (cmd_stop),
        .cmd_read (cmd_read),
        .cmd_write(cmd_write),
        .ack_in   (ack_in),
        .ack_out  (ack_out),
        .tx_data  (tx_data),
        .rx_data  (rx_data),
        .done     (done),
        .busy     (busy)
    );

    I2C_Master_top U_I2C_Master_IP (
        .clk      (s00_axi_aclk),
        .rst_n    (s00_axi_aresetn),
        .cmd_start(cmd_start),
        .cmd_write(cmd_write),
        .cmd_read (cmd_read),
        .cmd_stop (cmd_stop),
        .tx_data  (tx_data),
        .rx_data  (rx_data),
        .ack_in   (ack_in),
        .ack_out  (ack_out),
        .busy     (busy),
        .done     (done),
        .scl      (scl),
        .sda      (sda)
    );

    assign intr = intr_en & tr_done;
    // User logic ends

endmodule

`timescale 1ns / 1ps

module I2C_Transaction #(
    parameter DATA_WIDTH = 8
) (
    input             clk,
    input             rst_n,
    input             start,
    // AXI Slave Register
    input      [ 6:0] addr,
    input             is_read,    // i2c_addr register [7]
    input      [ 1:0] dataNum,
    input      [31:0] tdr,
    output reg [31:0] rdr,
    output reg        tr_done,
    output            tr_busy,
    // I2C Master IP
    output reg        cmd_start,
    output reg        cmd_stop,
    output reg        cmd_read,
    output reg        cmd_write,
    output reg        ack_in,
    input             ack_out,
    output reg [ 7:0] tx_data,
    input      [ 7:0] rx_data,
    input             done,
    input             busy
);

    localparam [3:0] IDLE = 4'd0;
    localparam [3:0] CMD_START = 4'd1;
    localparam [3:0] WAIT_START = 4'd2;
    localparam [3:0] CMD_ADDR = 4'd3;
    localparam [3:0] WAIT_ADDR = 4'd4;
    localparam [3:0] CMD_WRITE = 4'd5;
    localparam [3:0] WAIT_WRITE = 4'd6;
    localparam [3:0] CMD_READ = 4'd7;
    localparam [3:0] WAIT_READ = 4'd8;
    localparam [3:0] CMD_STOP = 4'd9;
    localparam [3:0] WAIT_STOP = 4'd10;

    reg [3:0] state;

    reg [7:0] byte_cnt;  // to count number of data

    assign tr_busy = (state != IDLE);

    // Register for Latching
    reg [ 6:0] addr_r;
    reg        is_read_r;
    reg [ 1:0] dataNum_r;
    reg [31:0] tdr_r;

    // ---------------------------------
    // [1] Transaction Logic - FSM
    // ---------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            state     <= IDLE;
            cmd_start <= 1'b0;
            cmd_write <= 1'b0;
            cmd_read  <= 1'b0;
            cmd_stop  <= 1'b0;
            ack_in    <= 1'b0;
            tx_data   <= 8'd0;
            byte_cnt  <= 8'd0;
            rdr   <= 32'd0;
            tr_done   <= 1'b0;
            addr_r    <= 7'd0;
            is_read_r <= 1'b0;
            dataNum_r <= 2'd0;
            tdr_r     <= 32'd0;
        end else begin
            cmd_start <= 1'b0;
            cmd_write <= 1'b0;
            cmd_read  <= 1'b0;
            cmd_stop  <= 1'b0;
            tr_done   <= 1'b0;

            case (state)
                IDLE: begin
                    if (start) begin
                        // 입력값 캡처 (트랜잭션 중 변경 방지)
                        addr_r    <= addr;
                        is_read_r <= is_read;
                        dataNum_r <= dataNum;
                        tdr_r     <= tdr;
                        byte_cnt  <= 8'd0;
                        state     <= CMD_START;
                    end
                end

                CMD_START: begin
                    cmd_start <= 1'b1;  // 1-cycle 펄스
                    state     <= WAIT_START;
                end
                WAIT_START: begin
                    if (done) state <= CMD_ADDR;
                end

                CMD_ADDR: begin
                    cmd_write <= 1'b1;  // 1-cycle 펄스
                    tx_data   <= {addr_r, is_read_r};
                    state     <= WAIT_ADDR;
                end
                WAIT_ADDR: begin
                    if (done) begin
                        if (ack_out) begin  // NACK
                            state <= CMD_STOP;  // 즉시 STOP
                        end else if (is_read_r) begin
                            state <= CMD_READ;
                        end else begin
                            state <= CMD_WRITE;
                        end
                    end
                end

                CMD_WRITE: begin
                    cmd_write <= 1'b1;  // 1-cycle 펄스
                    tx_data   <= tdr_r[byte_cnt*8+:8];
                    state     <= WAIT_WRITE;
                end
                WAIT_WRITE: begin
                    if (done) begin
                        if (byte_cnt == dataNum_r) begin
                            state <= CMD_STOP;
                        end else begin
                            byte_cnt <= byte_cnt + 1;
                            state    <= CMD_WRITE;
                        end
                    end
                end

                CMD_READ: begin
                    cmd_read <= 1'b1;  // 1-cycle 펄스
                    if (byte_cnt == dataNum_r)
                        ack_in <= 1'b1;  // NACK (마지막 바이트)
                    else ack_in <= 1'b0;  // ACK  (계속 읽기)
                    state <= WAIT_READ;
                end
                WAIT_READ: begin
                    if (done) begin
                        rdr[byte_cnt*8+:8] <= rx_data;
                        if (byte_cnt == dataNum_r) begin
                            state <= CMD_STOP;
                        end else begin
                            byte_cnt <= byte_cnt + 1;
                            state    <= CMD_READ;
                        end
                    end
                end

                CMD_STOP: begin
                    cmd_stop <= 1'b1;  // 1-cycle 펄스
                    state    <= WAIT_STOP;
                end
                WAIT_STOP: begin
                    // I2C_Master STOP 완료 감지: busy=0 (done 미발생)
                    if (!busy) begin
                        tr_done <= 1'b1;
                        state   <= IDLE;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule

`timescale 1ns / 1ps

module I2C_Master_top (
    input wire clk,
    input wire rst_n,
    // command port
    input wire cmd_start,
    input wire cmd_write,
    input wire cmd_read,
    input wire cmd_stop,
    // internal port
    input wire [7:0] tx_data,
    output wire [7:0] rx_data,
    input wire ack_in,  // read 시 master가 보낼 ACK(0)/NACK(1)
    output wire ack_out,  // write 시 slave로부터 받은 ACK(0)/NACK(1)
    output wire busy,
    output wire done,
    // external i2c port
    output wire scl,
    inout wire sda
);
    wire sda_o, sda_i;

    assign sda_i = sda;
    assign sda   = sda_o ? 1'bz : 1'b0;

    reg sdasync1, sdasync2;

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            sdasync1 <= 0;
            sdasync2 <= 0;
        end else begin
            sdasync1 <= sda_i;
            sdasync2 <= sdasync1;
        end
    end

    I2C_Master u_i2c_master (
        .clk      (clk),
        .rst_n    (rst_n),
        .cmd_start(cmd_start),
        .cmd_write(cmd_write),
        .cmd_read (cmd_read),
        .cmd_stop (cmd_stop),
        .tx_data  (tx_data),
        .rx_data  (rx_data),
        .ack_in   (ack_in),
        .ack_out  (ack_out),
        .busy     (busy),
        .done     (done),
        .scl      (scl),
        .sda_o    (sda_o),
        .sda_i    (sdasync2)
    );
endmodule

module I2C_Master (
    input wire clk,
    input wire rst_n,
    // command port
    input wire cmd_start,
    input wire cmd_write,
    input wire cmd_read,
    input wire cmd_stop,
    // internal port
    input wire [7:0] tx_data,
    output reg [7:0] rx_data,
    input wire ack_in,  // read 시 master가 보낼 ACK(0)/NACK(1)
    output reg ack_out,  // write 시 slave로부터 받은 ACK(0)/NACK(1)
    output wire busy,
    output reg done,
    // external i2c port
    output wire scl,
    output wire sda_o,
    input wire sda_i
);

    localparam [2:0] IDLE = 3'd0;
    localparam [2:0] START = 3'd1;
    localparam [2:0] WAIT_CMD = 3'd2;
    localparam [2:0] DATA = 3'd3;
    localparam [2:0] DATA_ACK = 3'd4;
    localparam [2:0] STOP = 3'd5;


    reg [2:0] state;

    reg [7:0] div_cnt;
    reg       qtr_tick;  // 1/4 SCL 주기마다 1clk 펄스
    reg       scl_r;
    reg       sda_r;
    reg [1:0] step;  // 상태 내 쿼터 진행 단계 (0~3)
    reg [7:0] tx_shift_reg;
    reg [7:0] rx_shift_reg;
    reg [2:0] bit_cnt;
    reg       is_read;
    reg       ack_in_r;

    assign scl   = scl_r;
    assign sda_o = sda_r;
    assign busy  = (state != IDLE);

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            div_cnt  <= 0;
            qtr_tick <= 1'b0;
        end else begin
            if (div_cnt == 250 - 1) begin
                div_cnt  <= 0;
                qtr_tick <= 1'b1;
            end else begin
                div_cnt  <= div_cnt + 1;
                qtr_tick <= 1'b0;
            end
        end
    end


    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            state        <= IDLE;
            scl_r        <= 1'b1;  // idle: SCL High
            sda_r        <= 1'b1;  // idle: SDA High (Hi-Z, pull-up high)
            step         <= 0;
            done         <= 1'b0;
            tx_shift_reg <= 0;
            rx_shift_reg <= 0;
            rx_data      <= 0;
            is_read      <= 1'b0;
            bit_cnt      <= 0;
            ack_in_r     <= 1'b1;
            ack_out      <= 0;
        end else begin
            done <= 1'b0;

            case (state)
                IDLE: begin
                    scl_r <= 1'b1;
                    sda_r <= 1'b1;
                    if (cmd_start) begin
                        state <= START;
                        step  <= 0;
                    end
                end
                START: begin
                    if (qtr_tick) begin
                        case (step)
                            2'd0: begin
                                sda_r <= 1'b1;
                                scl_r <= 1'b1;
                                step  <= 2'd1;
                            end
                            2'd1: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b1;
                                step  <= 2'd2;
                            end
                            2'd2: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b0;
                                step  <= 2'd3;
                            end
                            2'd3: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b0;
                                step  <= 2'd0;
                                done  <= 1'b1;
                                state <= WAIT_CMD;
                            end
                        endcase
                    end
                end
                WAIT_CMD: begin
                    if (cmd_write) begin
                        tx_shift_reg <= tx_data;
                        bit_cnt      <= 0;
                        is_read      <= 1'b0;
                        state        <= DATA;
                    end else if (cmd_read) begin
                        rx_shift_reg <= 0;
                        bit_cnt      <= 0;
                        is_read      <= 1'b1;
                        ack_in_r     <= ack_in;
                        state        <= DATA;
                    end else if (cmd_stop) begin
                        state <= STOP;
                    end else if (cmd_start) begin
                        state <= START;
                    end
                end
                DATA: begin
                    if (qtr_tick) begin
                        case (step)
                            2'd0: begin
                                step  <= 2'd1;
                                scl_r <= 1'b0;
                                sda_r <= is_read ? 1'b1 : tx_shift_reg[7];
                            end
                            2'd1: begin
                                step  <= 2'd2;
                                scl_r <= 1'b1;
                            end
                            2'd2: begin
                                step  <= 2'd3;
                                scl_r <= 1'b1;
                                if (is_read) begin
                                    rx_shift_reg <= {rx_shift_reg[6:0], sda_i};
                                end
                            end
                            2'd3: begin
                                step  <= 2'd0;
                                scl_r <= 1'b0;
                                if (!is_read) begin
                                    tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                                end
                                if (bit_cnt == 7) begin
                                    state <= DATA_ACK;
                                end else begin
                                    bit_cnt <= bit_cnt + 1;
                                end
                            end
                        endcase
                    end
                end
                DATA_ACK: begin
                    if (qtr_tick) begin
                        case (step)
                            2'd0: begin
                                step  <= 2'd1;
                                scl_r <= 1'b0;
                                if (is_read) begin
                                    sda_r <= ack_in_r;
                                end else begin
                                    sda_r <= 1'b1;
                                end
                            end
                            2'd1: begin
                                step  <= 2'd2;
                                scl_r <= 1'b1;
                            end
                            2'd2: begin
                                step  <= 2'd3;
                                scl_r <= 1'b1;
                                if (!is_read) begin
                                    ack_out <= sda_i;
                                end else begin
                                    rx_data <= rx_shift_reg;
                                end
                            end
                            2'd3: begin
                                step  <= 2'd0;
                                scl_r <= 1'b0;
                                done  <= 1'b1;
                                state <= WAIT_CMD;
                            end
                        endcase
                    end
                end
                STOP: begin
                    if (qtr_tick) begin
                        case (step)
                            2'd0: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b0;
                                step  <= 2'd1;
                            end
                            2'd1: begin
                                sda_r <= 1'b0;
                                scl_r <= 1'b1;
                                step  <= 2'd2;
                            end
                            2'd2: begin
                                sda_r <= 1'b1;
                                scl_r <= 1'b1;
                                step  <= 2'd3;
                            end
                            2'd3: begin
                                sda_r <= 1'b1;
                                scl_r <= 1'b1;
                                step  <= 2'd0;
                                state <= IDLE;
                            end
                        endcase
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
