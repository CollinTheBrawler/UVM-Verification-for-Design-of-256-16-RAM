class ram_monitor extends uvm_monitor;
     // register the monitor in the UVM factory
`uvm_component_utils(ram_monitor)
     //Declare virtual interface
virtual ram_interface ram_vif;
     // Analysis port to broadcast results to scoreboard 
     uvm_analysis_port #(ram_transaction) Mon2Sb_port;

     function new(string name, uvm_component parent);
       super.new(name, parent);
     endfunction
     
     function void build_phase(uvm_phase phase);
       // Get interface reference from config database
if(!uvm_config_db#(virtual ram_interface)::get(this, "","ram_vif", ram_vif)) begin
 `uvm_error("", "uvm_config_db::get failed")
end
       //Instantiate Monitor analysis port
Mon2Sb_port = new("Mon2Sb",this);
     endfunction

     task run_phase(uvm_phase phase);

         //Declare and instantiate ram_transaction
ram_transaction trans;
 trans = new ("trans");
         //Fork off a forever loop to monitor dut signals, pack and send it to scoreboard
fork
 forever begin
 @(ram_vif.monitor_if_mp.monitor_cb)
 begin
 if(ram_vif.monitor_if_mp.monitor_cb.rd_valid)
 begin
 trans.address =
ram_vif.monitor_if_mp.monitor_cb.address;
 trans.data = ram_vif.monitor_if_mp.monitor_cb.data;
 trans.rd_req = 1'b1;
 Mon2Sb_port.write(trans);
 end
 if(ram_vif.monitor_if_mp.monitor_cb.wr_req)
 begin
 trans.address =
ram_vif.monitor_if_mp.monitor_cb.address;
 trans.data = ram_vif.monitor_if_mp.monitor_cb.data;
 trans.wr_req =
ram_vif.monitor_if_mp.monitor_cb.wr_req;
 Mon2Sb_port.write(trans);
 end
 end
 end
join
     endtask : run_phase

endclass : ram_monitor
