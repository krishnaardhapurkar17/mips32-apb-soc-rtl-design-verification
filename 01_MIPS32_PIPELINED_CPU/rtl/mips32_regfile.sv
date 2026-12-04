`timescale 1ns/1ps

module mips32_regfile (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [4:0]  read_address_a_i,
    input  logic [4:0]  read_address_b_i,
    output logic [31:0] read_data_a_o,
    output logic [31:0] read_data_b_o,
    input  logic        write_enable_i,
    input  logic [4:0]  write_address_i,
    input  logic [31:0] write_data_i
);
    logic [31:0] registers [0:31];
    integer index;

    assign read_data_a_o = (read_address_a_i == 5'd0)
        ? 32'b0 : registers[read_address_a_i];
    assign read_data_b_o = (read_address_b_i == 5'd0)
        ? 32'b0 : registers[read_address_b_i];

    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            for (index = 0; index < 32; index = index + 1)
                registers[index] <= 32'b0;
        end else if (write_enable_i && write_address_i != 5'd0) begin
            registers[write_address_i] <= write_data_i;
        end
    end
endmodule
