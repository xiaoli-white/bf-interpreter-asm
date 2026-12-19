ASM := $(wildcard *.asm)
OBJ := $(ASM:.asm=.o)

TARGET := build/bf

all: $(TARGET)
$(TARGET): $(OBJ)
	mkdir -p build
	ld $^ -o $@

%.o: %.asm
	nasm -Wall -Wno-reloc-rel-dword -f elf64 $< -o $@

.PHONY: all

clean:
	rm -rf build $(OBJ)
