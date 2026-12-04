`timescale 1ns/1ps

module cpu_apb_bridge (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        request_valid_i,
    input  logic        request_write_i,
    input  logic [31:0] request_address_i,
    input  logic [31:0] request_write_data_i,
    output logic        request_ready_o,
    output logic [31:0] request_read_data_o,
    output logic        request_error_o,
    output logic        PSEL,
    output logic        PENABLE,
    output logic        PWRITE,
    output logic [31:0] PADDR,
    output logic [31:0] PWDATA,
    input  logic [31:0] PRDATA,
    input  logic        PREADY,
    input  logic        PSLVERR
);
    typedef enum logic [1:0] {
        IDLE,
        SETUP,
        ACCESS
    } bridge_state_t;

    bridge_state_t state;
    logic request_write;
    logic [31:0] request_address;
    logic [31:0] request_write_data;

    assign PSEL = (state != IDLE);
    assign PENABLE = (state == ACCESS);
    assign PWRITE = request_write;
    assign PADDR = request_address;
    assign PWDATA = request_write_data;
    assign request_ready_o = (state == ACCESS) && PREADY;
    assign request_read_data_o = PRDATA;
    assign request_error_o = (state == ACCESS) && PREADY && PSLVERR;

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            state <= IDLE;
            request_write <= 1'b0;
            request_address <= 32'b0;
            request_write_data <= 32'b0;
        end else begin
            case (state)
                IDLE: begin
                    if (request_valid_i) begin
                        request_write <= request_write_i;
                        request_address <= request_address_i;
                        request_write_data <= request_write_data_i;
                        state <= SETUP;
                    end
                end
                SETUP: state <= ACCESS;
                ACCESS: begin
                    if (PREADY)
                        state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
