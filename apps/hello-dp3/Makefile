DEVKITPRO ?= ../../_GIT_IGNORE__/toolchain/devkitPro
DEVKITSH4 ?= $(DEVKITPRO)/devkitSH4
TOOLS ?= $(DEVKITPRO)/tools/bin

export DEVKITPRO
export DEVKITSH4

CC := $(DEVKITSH4)/bin/sh-elf-gcc
ELF2D01 := $(TOOLS)/elf2d01

TARGET := hello3
MODNAME := hello3
APPID := HDPL3
APPTITLE := Hello DP3
HELLO_WAIT_ITERATIONS ?= 60000000UL

MACHDEP := -mb -m3 -mexword -mrenesas
CFLAGS := -O2 -Wall -Wextra -Wno-main -DHELLO_WAIT_ITERATIONS=$(HELLO_WAIT_ITERATIONS)
LDFLAGS := -nostdlib -Wl,-Map,$(TARGET).elf.map

CFILES := $(wildcard src/*.c)
SFILES := $(wildcard src/*.S)
OBJECTS := $(CFILES:.c=.o) $(SFILES:.S=.o)
HTMLINFILES := $(wildcard html/cn/*.htm.in)
HTML := $(HTMLINFILES:.htm.in=.htm)

.PHONY: all app clean

all: app

app: $(TARGET).d01 $(HTML)
	mkdir -p build/cn/$(APPID)
	cp $(TARGET).d01 build/cn/$(APPID)/
	cp html/cn/*.htm build/cn/$(APPID)/
	touch build/cn/$(APPID)/fileinfo.cji

$(TARGET).d01: $(TARGET).elf
	$(ELF2D01) -m $(MODNAME) $< $@

$(TARGET).elf: $(OBJECTS)
	$(CC) $(MACHDEP) $(LDFLAGS) $(OBJECTS) -o $@

src/%.o: src/%.c
	$(CC) $(MACHDEP) $(CFLAGS) -c $< -o $@

src/%.o: src/%.S
	$(CC) -x assembler-with-cpp $(MACHDEP) -c $< -o $@

%.htm: %.htm.in
	sed -e 's/@APPTITLE/$(APPTITLE)/g' \
	    -e 's/@APPID/$(APPID)/g' \
	    -e 's/@APPMOD/$(MODNAME).d01/g' $< | \
	    awk '{ printf "%s\r\n", $$0 }' > $@

clean:
	rm -rf build $(HTML) $(OBJECTS) $(TARGET).elf $(TARGET).elf.map $(TARGET).d01
