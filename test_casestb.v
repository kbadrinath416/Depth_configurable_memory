`include "test_cases.v"
module tb;
	parameter width=8;
	parameter depth=32;
	parameter addr_width=$clog2(depth);
	reg clk,res,wr_rd,valid;
	reg [width-1:0]wdata;
	reg [addr_width-1:0]addr;
	wire [width-1:0]rdata;
	wire ready;
	integer i;
	reg [20*8-1:0]test;
	memory dut(clk,res,addr,wr_rd,wdata,rdata,valid,ready);
	always #5 clk=~clk;
	initial begin
		clk=0;
		res=1;
		addr=0;
		wdata=0;
		valid=0;
		repeat (2) @(posedge clk);
		res=0;
		$value$plusargs("test=%0s",test);
//1wr_1rd    =a
//5wr_5r	   =b		
//fd_wr_fd_rd=c
//fd_wr_bd_rd=d
//bd_wr_fd_rd=e
//bd_wr_bd_rd=f
//quarter-1  =g
//quarter-2  =h
//quarter-3  =i
//quarter-4  =j
//consecutive=k
		case(test)
			"a":begin//1wr_1rd
				write(15,1);
				read(15,1);
			end
			"b":begin//5wr_5rd
				write(10,5);
				read(10,5);
			end
			"c":begin//fd_wr_fd_rd
				write(0,depth);
				read(0,depth);
			end
			"d":begin//fd_wr_bd_rd
				write(0,depth);
				bd_read();
			end
			"e":begin//bd_wr_fd_rd
				bd_write();
				read(0,depth);
			end
			"f":begin//bd_wr_bd_rd
				bd_write();
				bd_read();
			end
			"g":begin//1st quarter
				write(0,(depth/4));
				read(0,(depth/4));
			end
			"h":begin//2nd quarter
				write((depth/4),(depth/4));
				read((depth/4),(depth/4));
			end
			"i":begin//3rd quarter
				write((depth/2),(depth/4));
				read((depth/2),(depth/4));
			end
			"j":begin//4th quarter
				write((3*depth)/4,(depth/4));
				read((3*depth)/4,(depth/4));
			end
			"k":begin//consecutive_wr_rd
				cwr_crd(13,25);
			end
		endcase
	end
	//write
	task write(input reg[addr_width-1:0]start,input reg[addr_width:0]num);
	begin
	for(i=start;i<=num;i=i+1)begin
	@(posedge clk);
		wr_rd=1;
		addr=i;
		wdata=i*2;//$urandom_range(10,20);
		valid=1;
		wait(ready==1);end
/*	@(posedge clk);
	wr_rd=0;
	addr=0;
	wdata=0;
	valid=0;*/

	end
	endtask
	//read
	task read(input reg[addr_width-1:0]start,input reg[addr_width:0]num);
		begin
		for(i=start;i<(start+num);i=i+1)begin
			@(posedge clk);
			wr_rd=0;
			addr=i;
			valid=1;
			wait(ready==1);end
		/*@(posedge clk);
		wr_rd=0;
		addr=0;
		valid=0;*/
		end
	endtask
	task bd_write();begin
		$readmemb("input.bin",dut.mem);
	end
	endtask
	task bd_read();begin
		$writememb("output.bin",dut.mem);
	end
	endtask
	task cwr_crd(input integer start,input integer num);begin
		for(i=start;i<=num;i=i+1)begin
			@(posedge clk);
			wr_rd=1;
			addr=i;
			wdata=i*2;//$urandom_range(10,20);
			valid=1;
			wait(ready==1);
			
			@(posedge clk);
			wr_rd=0;
			addr=i;
			valid=1;
			wait(ready==1);
		end
	end
	endtask
		initial begin
			#500;
			$finish;
		end
endmodule




