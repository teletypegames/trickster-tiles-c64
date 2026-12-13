# -----------------------------------------
# Makefile – C64 project builder (ACME + VICE)
# -----------------------------------------

PROJECT = trickster-tiles-c64

ASM    = acme
EMU    = x64sc
SRC    = main.asm
SRCS   = $(wildcard *.asm) $(wildcard gfx/*.asm)
TARGET ?= $(PROJECT).prg

METADATA = we.metadata.json

UNAME_S := $(shell uname -s)

# CI/CD variables
VERSION_FILE = .version

all: build

deps:
ifeq ($(UNAME_S),Darwin)
	@command -v brew >/dev/null 2>&1 || { echo "Homebrew kell ehhez. Telepitsd: https://brew.sh"; exit 1; }
	brew install acme vice
else
	@echo "A 'deps' target csak macOS-en (Darwin) automatikus. Detektalt OS: $(UNAME_S)"
	@echo "Telepitsd kezzel: acme assembler + VICE emulator (x64sc)."
	@exit 1
endif

build: $(TARGET)

include lib/acmelib/acmelib.mk

$(TARGET): $(SRCS) $(ACMELIB_SRCS)
	$(ASM) -f cbm -o $(TARGET) $(SRC)

run: build
	$(EMU) $(TARGET)

# test builds: start straight in level L (make level L=3), or let
# the scripted joystick solve it (make solve L=3)
level:
	$(ASM) -DAUTOLEVEL=$(L) -f cbm -o $(PROJECT)-level.prg $(SRC)
	$(EMU) $(PROJECT)-level.prg

solve:
	$(ASM) -DAUTOLEVEL=$(L) -DSCRIPT=$(L) -f cbm -o $(PROJECT)-solve.prg $(SRC)
	$(EMU) $(PROJECT)-solve.prg

clear:
	rm -f $(TARGET) $(PROJECT)-*.prg $(PROJECT)-*.metadata.json $(VERSION_FILE)

rebuild: clear build

rebuildrun: clear build run

.PHONY: all deps build run level solve clear rebuild rebuildrun
