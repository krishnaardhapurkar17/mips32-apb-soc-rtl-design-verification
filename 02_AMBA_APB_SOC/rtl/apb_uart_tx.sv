`timescale 1ns/1ps

module apb_uart_tx #(
    parameter logic [31:0] DEFAULT_BAUD_DIVISOR = 32'd434
) (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [7:0]  PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PREADY_i,
    output logic [31:0] PRDATA,
    output logic        PREADY_o,
    output logic        PSLVERR,
    output logic        uart_tx_o,
    output logic        uart_busy_o
);
    typedef enum logic [1:0] {
        TX_IDLE,
        TX_START,
        TX_DATA,
        TX_STOP
    } tx_state_t;

    tx_state_t state;
    logic [7:0] shift_reg;
    logic [2:0] bit_index;
    logic [31:0] baud_divisor;
    logic [31:0] baud_count;
    logic        enabled;
    logic        transfer_complete;
    logic        write_error;
    logic [31:0] effective_divisor;

    assign PREADY_o = 1'b1;
    assign uart_busy_o = (state != TX_IDLE);
    assign effective_divisor = (baud_divisor == 0) ? 32'd1 : baud_divisor;
    assign transfer_complete = PSEL && PENABLE && PREADY_i && !PSLVERR;

    always_comb begin
        PRDATA = 32'b0;
        PSLVERR = 1'b0;
        write_error = 1'b0;
        if (PSEL) begin
            case (PADDR[7:0])
                8'h00: begin
                    if (PENABLE && !PWRITE)
                        write_error = 1'b1;
                    else if (PENABLE && (!enabled || uart_busy_o))
                        write_error = 1'b1;
                end
                8'h04: begin
                    PRDATA[0] = uart_busy_o;
                    PRDATA[1] = enabled && !uart_busy_o;
                    if (PENABLE && PWRITE)
                        write_error = 1'b1;
                end
                8'h08: begin
                    PRDATA[0] = enabled;
                end
                8'h0C: begin
                    PRDATA = baud_divisor;
                    if (PENABLE && PWRITE && uart_busy_o)
                        write_error = 1'b1;
                end
                default: begin
                    if (PENABLE)
                        write_error = 1'b1;
                end
            endcase
        end
        PSLVERR = PSEL && PENABLE && write_error;
    end

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            state <= TX_IDLE;
            shift_reg <= 8'b0;
            bit_index <= 3'b0;
            baud_divisor <= DEFAULT_BAUD_DIVISOR;
            baud_count <= 32'b0;
            enabled <= 1'b0;
            uart_tx_o <= 1'b1;
        end else begin
            if (transfer_complete && PWRITE) begin
                case (PADDR[7:0])
                    8'h08: enabled <= PWDATA[0];
                    8'h0C: baud_divisor <= PWDATA;
                    default: begin
                    end
                endcase
            end

            case (state)
                TX_IDLE: begin
                    uart_tx_o <= 1'b1;
                    if (transfer_complete && PWRITE && PADDR[7:0] == 8'h00) begin
                        shift_reg <= PWDATA[7:0];
                        bit_index <= 3'b0;
                        baud_count <= effective_divisor - 1'b1;
                        uart_tx_o <= 1'b0;
                        state <= TX_START;
                    end
                end
                TX_START: begin
                    if (baud_count == 0) begin
                        uart_tx_o <= shift_reg[0];
                        baud_count <= effective_divisor - 1'b1;
                        state <= TX_DATA;
                    end else begin
                        baud_count <= baud_count - 1'b1;
                    end
                end
                TX_DATA: begin
                    if (baud_count == 0) begin
                        baud_count <= effective_divisor - 1'b1;
                        if (bit_index == 3'd7) begin
                            uart_tx_o <= 1'b1;
                            state <= TX_STOP;
                        end else begin
                            bit_index <= bit_index + 1'b1;
                            uart_tx_o <= shift_reg[bit_index + 1'b1];
                        end
                    end else begin
                        baud_count <= baud_count - 1'b1;
                    end
                end
                TX_STOP: begin
                    if (baud_count == 0) begin
                        state <= TX_IDLE;
                        uart_tx_o <= 1'b1;
                    end else begin
                        baud_count <= baud_count - 1'b1;
                    end
                end
                default: begin
                    state <= TX_IDLE;
                    uart_tx_o <= 1'b1;
                end
            endcase
        end
    end
endmodule
