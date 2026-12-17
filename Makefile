SRC = src/modn_counter.v src/traffic_light.v src/top.v
all: test
test:
	iverilog -o build_counter.vvp src/modn_counter.v tb/tb_modn_counter.v && vvp build_counter.vvp
	iverilog -o build_top.vvp $(SRC) tb/tb_top.v && vvp build_top.vvp
clean:
	rm -f *.vvp *.vcd
