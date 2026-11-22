# Analog flow for the captouch Tiny Tapeout tile (SKY130).
#
#   make pdk       install the SKY130 PDK version used by the TT precheck (ciel)
#   make netlist   netlist the xschem schematic for simulation (sim/)
#   make sim       pre-layout sweeps: transfer function, RANGE settings, PVT corners
#                  (RANGE 0 and 3), clock, enable
#   make layout    regenerate the layout from mag/gen_layout.py
#   make drc       magic DRC on the full tile
#   make lvs       layout vs. xschem schematic (netgen, device sizes checked)
#   make pex       post-layout sweeps on the extracted tile (with parasitics)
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

.PHONY: all pdk netlist sim layout drc lvs pex gds magic xschem clean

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
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice transfer
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice range
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice corners 0
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice corners 3
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice clock
	$(SWEEP) ../$(BUILD)/pex/$(TOP).pex.spice enable

gds:
	mkdir -p gds lef
	cd mag && $(MAGIC_BATCH) export.tcl

magic:
	cd mag && $(MAGIC) -rcfile .magicrc $(TOP).mag

xschem:
	cd xschem && $(XSCHEM)

clean:
	rm -rf $(BUILD) sim/runs sim/captouch_sdm.spice tt_submission
