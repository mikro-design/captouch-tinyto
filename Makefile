# Local analog flow for the Tiny Tapeout SKY130 tile.
#
#   make pdk     install the SKY130 PDK version used by the TT precheck (ciel)
#   make init    create the empty tile layout in mag/ (once; won't overwrite)
#   make magic   open the layout in magic
#   make xschem  open xschem with the project library
#   make drc     run magic DRC on the layout
#   make gds     export gds/ and lef/ from the layout (commit these)

TOP      ?= tt_um_mikro_design_captouch
PDK_ROOT ?= $(HOME)/.ciel
PDK      ?= sky130A
# 1 = 3.3 V tile with a VAPWR stripe (also set uses_vapwr in info.yaml)
VAPWR    ?= 0
MAGIC    ?= magic
XSCHEM   ?= xschem
CIEL     ?= ciel

# Keep in sync with the precheck in TinyTapeout/tt-gds-action (ttsky26d)
PDK_VERSION := 0536d02d875c8f67dd7cca3902ac457e62f20005

export PDK_ROOT PDK TOP VAPWR

MAGIC_BATCH = cd mag && $(MAGIC) -dnull -noconsole -rcfile .magicrc

.PHONY: pdk init magic xschem drc gds clean

pdk:
	$(CIEL) enable --pdk-family sky130 --pdk-root $(PDK_ROOT) $(PDK_VERSION)

init:
	$(MAGIC_BATCH) init_project.tcl

magic:
	cd mag && $(MAGIC) -rcfile .magicrc $(TOP).mag

xschem:
	cd xschem && $(XSCHEM)

drc:
	$(MAGIC_BATCH) drc.tcl

gds:
	mkdir -p gds lef
	$(MAGIC_BATCH) export.tcl

clean:
	rm -rf sim/*.raw sim/*.log runs tt_submission
