# Analog flow for the captouch Tiny Tapeout tile (SKY130).
#
#   make pdk       install the SKY130 PDK version used by the TT precheck (ciel)
#   make netlist   netlist the xschem schematic for simulation (sim/)
#   make sim       pre-layout sweeps: transfer function, RANGE settings, PVT corners
#                  (RANGE 0 and 3), clock, enable
#   make mc        pre-layout Monte Carlo mismatch, 30 samples at RANGE 0 and 3,
#                  gain measured over 1024 cycles
#   make noise     pre-layout transient noise: resolution of a reading (hours)
#   make dynamic   pre-layout sine test (SINAD, ENOB, THD, SFDR) at RANGE / GAIN
#                  0/0, 0/1, 2/3, 3/3, and 0/1 and 3/3 at slow corners, with
#                  device noise (hours)
#   make read      readout testbench: counts for 15/16/17 and 35/36/37 pF electrodes,
#                  pre-layout, and after layout if `make pex` has extracted the tile
#   make layout    regenerate the layout from mag/gen_layout.py
#   make drc       magic DRC on the full tile
#   make lvs       layout vs. xschem schematic (netgen, device sizes checked)
#   make pex       post-layout sweeps, 15-sample Monte Carlo (1024 cycles) and
#                  sine tests on the extracted tile (wire R and C; a day or more)
#   make gds       export gds/ and lef/ (commit these)
#   make all       layout drc lvs gds
#   make magic / make xschem   open the tools

TOP      ?= tt_um_mikro_design_captouch
PDK_ROOT ?= $(HOME)/.ciel
PDK      ?= sky130A
MAGIC    ?= magic
NETGEN   ?= netgen
XSCHEM   ?= xschem
NGSPICE  ?= ngspice
PYTHON   ?= python3
CIEL     ?= ciel
BUILD    := build

# Keep in sync with the precheck in TinyTapeout/tt-gds-action (ttsky26d)
PDK_VERSION := 0536d02d875c8f67dd7cca3902ac457e62f20005

export PDK_ROOT PDK TOP MAGIC NGSPICE

MAGIC_BATCH = $(MAGIC) -dnull -noconsole -rcfile $(CURDIR)/mag/.magicrc
XSCHEM_NET  = cd xschem && $(XSCHEM) -n -s -q -x
SWEEP       = cd sim && $(PYTHON) sweep.py

.PHONY: all pdk netlist sim mc noise dynamic read layout drc lvs pex gds magic xschem clean

all: layout drc lvs gds

pdk:
	$(CIEL) enable --pdk-family sky130 --pdk-root $(PDK_ROOT) $(PDK_VERSION)

netlist:
	$(XSCHEM_NET) -o ../sim --tcl 'set top_is_subckt 1' captouch_sdm.sch

sim: netlist
	$(SWEEP) captouch_sdm.spice transfer
	$(SWEEP) captouch_sdm.spice range
	$(SWEEP) captouch_sdm.spice corners 0
	$(SWEEP) captouch_sdm.spice corners 3
	$(SWEEP) captouch_sdm.spice clock
	$(SWEEP) captouch_sdm.spice enable

mc: netlist
	$(SWEEP) captouch_sdm.spice mc 0 30 1 1024
	$(SWEEP) captouch_sdm.spice mc 3 30 1 1024

noise: netlist
	cd sim && $(PYTHON) noise.py captouch_sdm.spice

dynamic: netlist
	cd sim && $(PYTHON) dynamic.py captouch_sdm.spice 0 0
	cd sim && $(PYTHON) dynamic.py captouch_sdm.spice 0 1
	cd sim && $(PYTHON) dynamic.py captouch_sdm.spice 0 1 64 4 noise hh,85,1.62
	cd sim && $(PYTHON) dynamic.py captouch_sdm.spice 2 3
	cd sim && $(PYTHON) dynamic.py captouch_sdm.spice 3 3
	cd sim && $(PYTHON) dynamic.py captouch_sdm.spice 3 3 64 4 noise ss_hh,85,1.62

read: netlist
	$(SWEEP) captouch_sdm.spice read
	if [ -f $(BUILD)/pex/$(TOP).pex.spice ]; then $(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice read; fi

layout:
	cd mag && $(PYTHON) gen_layout.py

drc:
	cd mag && $(MAGIC_BATCH) drc.tcl

lvs:
	rm -rf $(BUILD)/lvs && mkdir -p $(BUILD)/lvs
	$(XSCHEM_NET) -o ../$(BUILD)/lvs --tcl 'set top_is_subckt 1; set lvs_netlist 1' $(TOP).sch
	printf '.include %s\n.include %s\n' $(TOP).spice \
		$(PDK_ROOT)/$(PDK)/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice \
		> $(BUILD)/lvs/schematic.spice
	cd $(BUILD)/lvs && MAGDIR=$(CURDIR)/mag $(MAGIC_BATCH) $(CURDIR)/mag/extract.tcl > extract.log 2>&1
	cd $(BUILD)/lvs && $(NETGEN) -batch lvs "$(TOP).layout.spice $(TOP)" "schematic.spice $(TOP)" \
		$(PDK_ROOT)/$(PDK)/libs.tech/netgen/$(PDK)_setup.tcl lvs.report > netgen.log 2>&1
	@grep -q 'Final result: Circuits match uniquely' $(BUILD)/lvs/lvs.report \
		&& ! grep -q 'Property errors were found' $(BUILD)/lvs/lvs.report \
		&& echo "LVS clean (report: $(BUILD)/lvs/lvs.report)" \
		|| (echo "LVS FAILED, see $(BUILD)/lvs/lvs.report"; exit 1)

pex:
	rm -rf $(BUILD)/pex && mkdir -p $(BUILD)/pex
	cd $(BUILD)/pex && PEX=1 MAGDIR=$(CURDIR)/mag $(MAGIC_BATCH) $(CURDIR)/mag/extract.tcl > extract.log 2>&1
	$(PYTHON) mag/pex_fix.py $(BUILD)/pex/$(TOP).rc.spice $(BUILD)/pex/$(TOP).c.spice > $(BUILD)/pex/$(TOP).pex.spice
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice transfer
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice range
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice corners 0
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice corners 3
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice clock
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice enable
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice read
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice mc 0 15 1 1024
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice mc 3 15 1 1024
	cd sim && $(PYTHON) dynamic.py ../$(BUILD)/pex/$(TOP).pex.spice 0 1
	cd sim && $(PYTHON) dynamic.py ../$(BUILD)/pex/$(TOP).pex.spice 3 3
	cd sim && $(PYTHON) dynamic.py ../$(BUILD)/pex/$(TOP).pex.spice 3 3 64 4 noise ss_hh,85,1.62

gds:
	mkdir -p gds lef
	cd mag && $(MAGIC_BATCH) export.tcl

magic:
	cd mag && $(MAGIC) -rcfile .magicrc $(TOP).mag

xschem:
	cd xschem && $(XSCHEM)

clean:
	rm -rf $(BUILD) sim/runs sim/captouch_sdm.spice tt_submission
