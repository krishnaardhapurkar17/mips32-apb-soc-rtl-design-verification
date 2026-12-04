`timescale 1ns/1ps

module apb_gpio (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [7:0]  PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PREADY_i,
    input  logic [31:0] gpio_input_i,
    output logic [31:0] PRDATA,
    output logic        PREADY_o,
    output logic        PSLVERR,
    output logic [31:0] gpio_output_o,
    output logic [31:0] gpio_direction_o
);
    logic [31:0] data_reg;
    logic [31:0] direction_reg;
    logic [31:0] input_sync1;
    logic [31:0] input_sync2;
    logic transfer_complete;

    assign PREADY_o = 1'b1;
    assign transfer_complete = PSEL && PENABLE && PREADY_i && !PSLVERR;
    assign gpio_output_o = data_reg;
    assign gpio_direction_o = direction_reg;

    always_comb begin
        PRDATA = 32'b0;
        PSLVERR = 1'b0;
        if (PSEL) begin
            case (PADDR[7:0])
                8'h00: PRDATA = data_reg;
                8'h04: PRDATA = direction_reg;
                8'h08: PRDATA = input_sync2;
                default: begin
                    PRDATA = 32'b0;
                    if (PENABLE)
                        PSLVERR = 1'b1;
                end
            endcase
            if (PENABLE && PWRITE && PADDR[7:0] == 8'h08)
                PSLVERR = 1'b1;
        end
    end

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            data_reg <= 32'b0;
            direction_reg <= 32'b0;
            input_sync1 <= 32'b0;
            input_sync2 <= 32'b0;
        end else begin
            input_sync1 <= gpio_input_i;
            input_sync2 <= input_sync1;
            if (transfer_complete && PWRITE) begin
                case (PADDR[7:0])
                    8'h00: data_reg <= PWDATA;
                    8'h04: direction_reg <= PWDATA;
                    default: begin
                    end
                endcase
            end
        end
    end
endmodule
