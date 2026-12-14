set_property SRC_FILE_INFO {cfile:c:/sandbox/FPGA/mmcm_learning/project/mmcm_learning.gen/sources_1/ip/mmcm_clock/mmcm_clock.xdc rfile:../project/mmcm_learning.gen/sources_1/ip/mmcm_clock/mmcm_clock.xdc id:1 order:EARLY scoped_inst:u_mmcm/inst} [current_design]
current_instance u_mmcm/inst
set_property src_info {type:SCOPED_XDC file:1 line:57 export:INPUT save:INPUT read:READ} [current_design]
set_input_jitter [get_clocks -of_objects [get_ports clk_in1]] 0.080
