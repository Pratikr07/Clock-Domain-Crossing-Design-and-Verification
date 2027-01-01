
# =====================================================
# ASYNCHRONOUS FIFO CLOCKS
# =====================================================

create_clock -name wr_clk -period 10.000 [get_ports wr_clk]
create_clock -name rd_clk -period 14.000 [get_ports rd_clk]


# =====================================================
# WRITE POINTER: wr_clk -> rd_clk
# 4-bit source pointer -> first read-domain synchronizer
# =====================================================

set wr_ptr_src [get_pins {
    wr_gray_reg[0]/Q
    wr_gray_reg[1]/Q
    wr_gray_reg[2]/Q
    wr_bin_reg[3]/Q
}]

set wr_ptr_dst [get_pins {
    wr_gray_sync1_reg[0]/D
    wr_gray_sync1_reg[1]/D
    wr_gray_sync1_reg[2]/D
    wr_gray_sync1_reg[3]/D
}]

# Write pointer: wr_clk -> rd_clk
set_max_delay -datapath_only 10.000 \
    -from [get_pins {
        wr_gray_reg[0]/C
        wr_gray_reg[1]/C
        wr_gray_reg[2]/C
        wr_bin_reg[3]/C
    }] \
    -to [get_pins {
        wr_gray_sync1_reg[0]/D
        wr_gray_sync1_reg[1]/D
        wr_gray_sync1_reg[2]/D
        wr_gray_sync1_reg[3]/D
    }]

set_bus_skew 10.000 \
    -from [get_cells {
        wr_gray_reg[0]
        wr_gray_reg[1]
        wr_gray_reg[2]
        wr_bin_reg[3]
    }] \
    -to [get_cells {
        wr_gray_sync1_reg[0]
        wr_gray_sync1_reg[1]
        wr_gray_sync1_reg[2]
        wr_gray_sync1_reg[3]
    }]


# =====================================================
# READ POINTER: rd_clk -> wr_clk
# 4-bit source pointer -> first write-domain synchronizer
# =====================================================

set rd_ptr_src [get_pins {
    rd_gray_reg[0]/Q
    rd_gray_reg[1]/Q
    rd_gray_reg[2]/Q
    rd_bin_reg[3]/Q
}]

set rd_ptr_dst [get_pins {
    rd_gray_sync1_reg[0]/D
    rd_gray_sync1_reg[1]/D
    rd_gray_sync1_reg[2]/D
    rd_gray_sync1_reg[3]/D
}]

set_max_delay -datapath_only 14.000 \
    -from [get_pins {
        rd_gray_reg[0]/C
        rd_gray_reg[1]/C
        rd_gray_reg[2]/C
        rd_bin_reg[3]/C
    }] \
    -to [get_pins {
        rd_gray_sync1_reg[0]/D
        rd_gray_sync1_reg[1]/D
        rd_gray_sync1_reg[2]/D
        rd_gray_sync1_reg[3]/D
    }]
set_bus_skew 10.000 \
    -from [get_cells {
        rd_gray_reg[0]
        rd_gray_reg[1]
        rd_gray_reg[2]
        rd_bin_reg[3]
    }] \
    -to [get_cells {
        rd_gray_sync1_reg[0]
        rd_gray_sync1_reg[1]
        rd_gray_sync1_reg[2]
        rd_gray_sync1_reg[3]
    }]
    
 