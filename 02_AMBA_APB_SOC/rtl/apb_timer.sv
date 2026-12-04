`timescale 1ns/1ps

module apb_timer (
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
    output logic        irq_o
);
    logic [31:0] count_reg;
    logic [31:0] compare_reg;
    logic [1:0]  control_reg;
    logic        expiry_flag;
    logic        transfer_complete;

    assign PREADY_o = 1'b1;
    assign transfer_complete = PSEL && PENABLE && PREADY_i && !PSLVERR;
    assign irq_o = expiry_flag;

    always_comb begin
        PRDATA = 32'b0;
        PSLVERR = 1'b0;
        if (PSEL) begin
            case (PADDR[7:0])
                8'h00: begin
                    PRDATA = count_reg;
                    if (PENABLE && PWRITE)
                        PSLVERR = 1'b1;
                end
                8'h04: PRDATA = compare_reg;
                8'h08: PRDATA = {29'b0, 1'b0, control_reg};
                8'h0C: PRDATA = {31'b0, expiry_flag};
                default: begin
                    if (PENABLE)
                        PSLVERR = 1'b1;
                end
            endcase
            if (PENABLE && PWRITE && PADDR[7:0] == 8'h0C)
                PSLVERR = 1'b0;
        end
    end

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            count_reg <= 32'b0;
            compare_reg <= 32'b0;
            control_reg <= 2'b0;
            expiry_flag <= 1'b0;
        end else begin
            if (transfer_complete && PWRITE) begin
                case (PADDR[7:0])
                    8'h04: compare_reg <= PWDATA;
                    8'h08: begin
                        control_reg <= {PWDATA[1], PWDATA[0]};
                        if (PWDATA[2])
                            count_reg <= 32'b0;
                    end
                    8'h0C: begin
                        if (PWDATA[0])
                            expiry_flag <= 1'b0;
                    end
                    default: begin
                    end
                endcase
            end

            if (control_reg[0] &&
                !(transfer_complete && PWRITE && PADDR[7:0] == 8'h08)) begin
                if (count_reg == compare_reg) begin
                    expiry_flag <= 1'b1;
                    if (control_reg[1])
                        count_reg <= 32'b0;
                    else
                        control_reg[0] <= 1'b0;
                end else begin
                    count_reg <= count_reg + 1'b1;
                end
            end
        end
    end
endmodule
