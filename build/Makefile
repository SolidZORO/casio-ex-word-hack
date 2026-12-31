CC := clang
BREW_PREFIX ?= /opt/homebrew
SRC_DIR := libexword-src/src
OBJ_DIR := obj
TARGET := exword
SOURCES := exword.c obex.c databuffer.c main.c dict.c util.c
OBJECTS := $(addprefix $(OBJ_DIR)/,$(SOURCES:.c=.o))

CPPFLAGS := -I$(BREW_PREFIX)/include -I$(BREW_PREFIX)/include/libusb-1.0 -I$(BREW_PREFIX)/opt/readline/include -I$(SRC_DIR)
CFLAGS := -O2 -g -Wall -Wextra -Wno-unused-parameter -Wno-pointer-sign
LDFLAGS := -L$(BREW_PREFIX)/lib -L$(BREW_PREFIX)/opt/readline/lib
LDLIBS := -lusb-1.0 -lreadline -liconv

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $(OBJECTS) $(LDLIBS)

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | $(OBJ_DIR)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(OBJ_DIR):
	mkdir -p $@

clean:
	rm -f $(OBJECTS) $(TARGET)

.PHONY: all clean
