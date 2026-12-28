module dip_display_select (
    input  wire sw1,  
    output wire       sel_sleep 
);

    assign sel_sleep = sw1;   

endmodule
