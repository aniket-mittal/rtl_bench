// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 112;
  localparam OW = 112;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_wb_stage dut (
    .clk_i(clk),
    .rst_ni(in_vec[111:111]),
    .en_wb_i(in_vec[110:110]),
    .instr_type_wb_i(in_vec[109:108]),
    .pc_id_i(in_vec[107:76]),
    .instr_is_compressed_id_i(in_vec[75:75]),
    .instr_perf_count_id_i(in_vec[74:74]),
    .rf_waddr_id_i(in_vec[73:69]),
    .rf_wdata_id_i(in_vec[68:37]),
    .rf_we_id_i(in_vec[36:36]),
    .dummy_instr_id_i(in_vec[35:35]),
    .rf_wdata_lsu_i(in_vec[34:3]),
    .rf_we_lsu_i(in_vec[2:2]),
    .lsu_resp_valid_i(in_vec[1:1]),
    .lsu_resp_err_i(in_vec[0:0]),
    .ready_wb_o(out_vec[111:111]),
    .rf_write_wb_o(out_vec[110:110]),
    .outstanding_load_wb_o(out_vec[109:109]),
    .outstanding_store_wb_o(out_vec[108:108]),
    .pc_wb_o(out_vec[107:76]),
    .perf_instr_ret_wb_o(out_vec[75:75]),
    .perf_instr_ret_compressed_wb_o(out_vec[74:74]),
    .perf_instr_ret_wb_spec_o(out_vec[73:73]),
    .perf_instr_ret_compressed_wb_spec_o(out_vec[72:72]),
    .rf_wdata_fwd_wb_o(out_vec[71:40]),
    .rf_waddr_wb_o(out_vec[39:35]),
    .rf_wdata_wb_o(out_vec[34:3]),
    .rf_we_wb_o(out_vec[2:2]),
    .dummy_instr_wb_o(out_vec[1:1]),
    .instr_done_wb_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 112'h081896e62b56395e1884e48f93c3;
    stim[1] = 112'h08c3f73a2567cf99c5c944149121;
    stim[2] = 112'hd02dbd70cfc35603dacbe11582e2;
    stim[3] = 112'hcd255905046b8fdff4f8963e6df5;
    stim[4] = 112'hfb9daef049b5424268c02c24acbd;
    stim[5] = 112'hcdb6981eded9b5f7a632885c2f73;
    stim[6] = 112'hc7add513395805c311d2261ccf31;
    stim[7] = 112'hc1bf90b237a1a5be21a74137a00a;
    stim[8] = 112'h8a3062c76d6a4b74361c0962f2e3;
    stim[9] = 112'hb0441e9fedc8a73d2a6e7ce9bfd1;
    stim[10] = 112'hb10862fef3aaa1ac855a966ba35e;
    stim[11] = 112'hc7f6d0c1a61c1fa6bfff66041244;
    stim[12] = 112'hafa3b24b7cdd3edcf1b20f7af221;
    stim[13] = 112'hf7d4c71379dc0ad7c7b8b44d2718;
    stim[14] = 112'h8357e375f9b47c2fffd790039348;
    stim[15] = 112'ha5fd659a478f86610c90a71ebdf6;
    stim[16] = 112'h80e1c1ada085673475626a7ad38f;
    stim[17] = 112'hf41a9e20406a9566e5a625624740;
    stim[18] = 112'hbf132f808bc86c8a07830cdd76f6;
    stim[19] = 112'hac85cf7146779e920ce06963fff3;
    stim[20] = 112'hf36c835e870c6e53997213087fef;
    stim[21] = 112'hb01388d17ccee127f936daaf4c1c;
    stim[22] = 112'h8c9c197ee4e361a675061e17df6d;
    stim[23] = 112'hd116e407229d3509df2781430bad;
    stim[24] = 112'hd99267ec31ab8d4cea6bd9bf59d4;
    stim[25] = 112'h8834d6c94de96f8140d901935eb7;
    stim[26] = 112'hd721545887db420905f0e4530f73;
    stim[27] = 112'hdec22dd918c2a8e04ac939e117ca;
    stim[28] = 112'he0b9077c16e1c83849b75acc3326;
    stim[29] = 112'had30f95570bdbf5e0f865f3e8f41;
    stim[30] = 112'ha7a8552f3d3a7c35b944e3031b01;
    stim[31] = 112'h841c3a46f5a1e51c3a224e20c496;
    stim[32] = 112'he96eaa9e68fb515d16ef29ea47f2;
    stim[33] = 112'hfc1b36e9ba5ceb7610661fc1747d;
    stim[34] = 112'hda7b59951968f1ab0355d36e185b;
    stim[35] = 112'he859c9c39605934d9098982800e4;
    stim[36] = 112'hcfa29ee9950d29de8531d0fd41c1;
    stim[37] = 112'hbf9e076efd8924403fd730311063;
    stim[38] = 112'hea9c137309c7c637c55bcb2f5117;
    stim[39] = 112'hdb544c9e735227f106abc29edfe5;
    stim[40] = 112'hc0db2f98319ae3a1205187bf01e3;
    stim[41] = 112'hff2bd4a741cf859638d7969f728e;
    stim[42] = 112'hc0a390e587e030bcefcb67325226;
    stim[43] = 112'he67a8d4a3ad1277e8e99bb5e2635;
    stim[44] = 112'hc28e6e1ee97352201f0a3ad624f8;
    stim[45] = 112'ha4300fa70468588c2ef26503404a;
    stim[46] = 112'h9b40a84553ac70c36bee95673e05;
    stim[47] = 112'hb5748ca1fa1593e3fed61e8c0d4d;
    stim[48] = 112'hc0d21ac9d9788ad4a7135e72f7d6;
    stim[49] = 112'h8744f73ea6acbad257a5bb0da6b9;
    stim[50] = 112'hba24139db0ccd72a8c484242cf6e;
    stim[51] = 112'h8dd2ab353f4563e9c78c27197b41;
    stim[52] = 112'hdbfbe463f9c3b5f46863f981c3c8;
    stim[53] = 112'hdded8cc1a964f05dcc771572598f;
    stim[54] = 112'hcda10dee1554c44b8e099914ebbe;
    stim[55] = 112'hd845a2d266fc75ceb1eb3f96c7d4;
    stim[56] = 112'hb63fb766d61feac01db2b10536a3;
    stim[57] = 112'hdfe1aae83f6ed2c46606db53f0dc;
    stim[58] = 112'h8597dee7d7b1f02bf0fb125aa690;
    stim[59] = 112'hb42090b1b97502f53d99833250a8;
    stim[60] = 112'hff2aef801fba139b7fb6c043596d;
    stim[61] = 112'heda94894034e280999a8236f8861;
    stim[62] = 112'hb3812b8e7ca011607079b9c0562e;
    stim[63] = 112'h929a35c418136b9a1dc178486ae3;
    for (c = 0; c < N; c = c + 1) begin
      #1 in_vec = stim[c];
      #3 sample;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if ($value$plusargs("actual=%s", act_file)) begin
      fd = $fopen(act_file, "w");
      for (c = 0; c < N; c = c + 1) $fdisplay(fd, "%h", act[c]);
      $fclose(fd);
    end
    if (!$test$plusargs("nocheck")) begin
      expv[0] = 112'h8xxxxxxxx0xxxxxxxxxx00000000;
      expv[1] = 112'h8xxxxxxxx0xxxxxxxxxx00000000;
      expv[2] = 112'h8xxxxxxxx0xxxxxxxxxx00000000;
      expv[3] = 112'h102dbd70c31ab01ed6f0963e6df4;
      expv[4] = 112'h6d255905025c7effa71aeff7fdbc;
      expv[5] = 112'h8b9daef040aa1213466800000001;
      expv[6] = 112'h6db6981ed3cdafbd31b66d7de98c;
      expv[7] = 112'he7add51330c02e188e560170c475;
      expv[8] = 112'he1bf90b2320d2df10de800000001;
      expv[9] = 112'h81bf90b2300d2df10de800000000;
      expv[10] = 112'h81bf90b2300d2df10dea966ba35c;
      expv[11] = 112'h81bf90b2300d2df10def66041244;
      expv[12] = 112'h67f6d0c1a2e0fd35ff8707e9affc;
      expv[13] = 112'h67f6d0c1a2e0fd35ff8707e9affc;
      expv[14] = 112'h47d4c71370e056be3d7702b5f1ec;
      expv[15] = 112'hc7d4c71370e056be3d77a7bffdfd;
      expv[16] = 112'h87d4c71370e056be3d726a7ad38c;
      expv[17] = 112'h87d4c71370e056be3d7000000000;
      expv[18] = 112'h841a9e204054ab372d1b0cdd76f5;
      expv[19] = 112'h841a9e204054ab372d1800000000;
      expv[20] = 112'h841a9e204054ab372d1a13087fec;
      expv[21] = 112'h436c835e8263729ccbc7dbbfee5c;
      expv[22] = 112'h436c835e8263729ccbc71f97ff7c;
      expv[23] = 112'h436c835e8263729ccbc79bd7effc;
      expv[24] = 112'h1116e40720e9a84ef9a3d9bf59d4;
      expv[25] = 112'h999267ec305c6a67536901935eb5;
      expv[26] = 112'h899267ec305c6a67536800000000;
      expv[27] = 112'hd72154588ada10482ff6d082417d;
      expv[28] = 112'h9ec22dd91015470256375acc3325;
      expv[29] = 112'hc0b9077c1a0e41c24db8720e126d;
      expv[30] = 112'h80b9077c100e41c24db800000000;
      expv[31] = 112'h80b9077c100e41c24dba4e20c494;
      expv[32] = 112'h80b9077c100e41c24db800000000;
      expv[33] = 112'h896eaa9e60da8ae8b73e1fc1747d;
      expv[34] = 112'h8c1b36e9b0e75bb0839000000001;
      expv[35] = 112'h5a7b599510478d581a5abc6ac0f4;
      expv[36] = 112'hc859c9c39a2c9a6c848164d36425;
      expv[37] = 112'hefa29ee992694ef429434a77a14d;
      expv[38] = 112'h8fa29ee990694ef42943cb2f5114;
      expv[39] = 112'hca9c1373003e31be2a73f39ffff5;
      expv[40] = 112'h9b544c9e70913f8835d000000001;
      expv[41] = 112'he0db2f9830d71d090267beff7a9d;
      expv[42] = 112'hcf2bd4a7407c2cb1c673e777de35;
      expv[43] = 112'h60a390e5820185e77ef9bb5e2634;
      expv[44] = 112'hc67a8d4a30893bf474b449dfa3a5;
      expv[45] = 112'he28e6e1ee09a9100f85800000001;
      expv[46] = 112'h828e6e1ee09a9100f85e95673e04;
      expv[47] = 112'h828e6e1ee09a9100f85e1e8c0d4c;
      expv[48] = 112'h828e6e1ee09a9100f85b5e72f7d4;
      expv[49] = 112'h60d21ac9d0c456a5385e22b529c4;
      expv[50] = 112'he0d21ac9d0c456a5385e62f7efed;
      expv[51] = 112'h80d21ac9d0c456a5385800000000;
      expv[52] = 112'h80d21ac9d0c456a5385800000000;
      expv[53] = 112'h9bfbe463f01dafa343771572598d;
      expv[54] = 112'hdded8cc1a02782ee6359bd17fbbd;
      expv[55] = 112'h6da10dee12a6225c70533f96c7d4;
      expv[56] = 112'h9845a2d262e3ae758fb800000001;
      expv[57] = 112'h8845a2d260e3ae758fbedb53f0dc;
      expv[58] = 112'h1fe1aae83376962330d800000000;
      expv[59] = 112'h1fe1aae83376962330d800000000;
      expv[60] = 112'h1fe1aae83376962330dec043596c;
      expv[61] = 112'h4f2aef8013d09cdbfdee84e6dfec;
      expv[62] = 112'h8da948940071404ccdd1b9c0562d;
      expv[63] = 112'h8da948940071404ccdd000000000;
      mismatches = 0;
      shown = 0;
      for (c = 0; c < N; c = c + 1) begin
        bad = 0;
        for (b = 0; b < OW; b = b + 1)
          if (expv[c][b] !== 1'bx && act[c][b] !== expv[c][b]) bad = 1;
        if (bad) begin
          mismatches = mismatches + 1;
          if (shown < 10) begin
            $display("MISMATCH cycle %0d: inputs=%h expected=%h got=%h", c, stim[c], expv[c], act[c]);
            shown = shown + 1;
          end
        end
      end
      if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
      else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    end
    $finish;
  end
endmodule
