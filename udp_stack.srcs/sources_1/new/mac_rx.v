`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/08/13 21:22:17
// Design Name: 
// Module Name: mac_rx
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module mac_rx#(
        parameter   P_TARGET_MAC = {8'h00,8'h00,8'h00,8'h00,8'h00,8'h00} ,
                    P_SOURCE_MAC = {8'h00,8'h00,8'h00,8'h00,8'h00,8'h00} ,
                    P_CRC_CHECK  = 1 
)(
        input           i_clk                   ,
        input           i_rst                   ,

        input[47:0]     i_target_mac            ,
        input           i_target_mac_valid      ,
        input[47:0]     i_source_mac            ,
        input           i_source_mac_valid      ,

        output[7 :0]    o_post_data             ,
        output          o_post_last             ,
        output          o_post_valid            ,
        output[15:0]    o_post_type             ,
        

        output[47:0]    o_rec_mac               ,
        output          o_rec_valid             ,
        output          o_crc_error             ,

        input[7 :0]     i_gmii_data             ,
        input           i_gmii_valid             
    );



reg[7 :0]       ro_post_data            ;
reg             ro_post_last            ;
reg             ro_post_valid           ;
reg[15:0]       ro_post_type            ; 
reg[7 :0]       ri_target_mac           ;  
reg[7 :0]       ri_source_mac           ;
reg[7 :0]       ri_gmii_data            ; 
reg[47:0]       r_rec_mac               ;
reg             ri_gmii_valid           ;
reg[15:0]       r_rec_cnt               ;
reg             r_header_check          ;
reg             r_header_access         ; 

//always@(posedge i_clk,posedge i_rst) 
//begin
//    if(i_rst)
//        ri_gmii_data <= 'd0;
//    else if(i_gmii_valid)
//        ri_gmii_data <= i_gmii_data;
//    else
//        ri_gmii_data <= ri_gmii_data;
//end
always@(posedge i_clk,posedge i_rst) 
begin
    if(i_rst)begin
        ri_gmii_data <= 'd0;
        ri_gmii_valid<= 'd0;
    end else begin
        ri_gmii_data <= i_gmii_data ;
        ri_gmii_valid<= i_gmii_valid;
    end
end

always@(posedge i_clk,posedge i_rst) 
begin
    if(i_rst)begin
        ri_target_mac <= P_TARGET_MAC;
    end else if(i_target_mac_valid)begin
        ri_target_mac <= i_target_mac;
    end else
        ri_target_mac <= ri_target_mac;
end

always@(posedge i_clk,posedge i_rst) 
begin
    if(i_rst)begin
        ri_source_mac <= P_SOURCE_MAC;
    end else if(i_source_mac_valid)begin
        ri_source_mac <= i_source_mac;
    end else
        ri_source_mac <= ri_source_mac;
end

always@(posedge i_clk,posedge i_rst) 
begin
    if(i_rst)begin
        r_rec_mac <= 'd0;
    end else if(ri_gmii_valid & r_header_access & r_rec_cnt >= 'd7 & r_rec_cnt <= 'd12)begin
        r_rec_mac <= {r_rec_mac[39:0],ri_gmii_data};
    end else begin
        r_rec_mac <= r_rec_mac;
    end
end

always@(posedge i_clk,posedge i_rst) 
begin
    if(i_rst)
        r_header_access <= 'd1;
    else if(r_rec_cnt >= 'd0 & r_rec_cnt <= 'd6 & !r_header_check)
        r_header_access <= 'd0;
    else
        r_header_access <= r_header_access;
end

always@(*)
begin
    case(r_rec_cnt)
    0,1,2,3,4,5 : r_header_check = ri_gmii_data == 8'h55 ? 1 : 0 ;
    6           : r_header_check = ri_gmii_data == 8'h55 || ri_gmii_data == 8'hd5 ? 1 : 0;
    default     : r_header_check = 1 ;
    endcase
end

//always@(posedge i_clk,posedge i_rst)
//begin
//    if(i_rst)
//        r_header_check <= 'd0;
//    else if(ri_gmii_valid)
//        case(r_rec_cnt)
//            0,1,2,3,4,5 :
//    else
//        r_header_check <= 'd0;
//end

always@(posedge i_clk,posedge i_rst)
begin
    if(i_rst)
        r_rec_cnt <= 'd0;
    else if()
        r_rec_cnt <= 'd0;
    else if(ri_gmii_valid)
        r_rec_cnt <= r_rec_cnt + 1;
    else
        r_rec_cnt <= 'd0;    
end

endmodule
