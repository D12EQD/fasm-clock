SRC_DIR = src
INC_DIR = inc
BUILD_DIR = build

TARGET = $(BUILD_DIR)/main
OBJ = $(BUILD_DIR)/main.o
SRC = $(SRC_DIR)/main.asm
INCS = $(wildcard $(INC_DIR)/*.inc)
ASMS = $(wildcard $(SRC_DIR)/*.asm)

FASM = fasm
LD = ld

# 动态链接器
DYNAMIC_LINKER = /lib64/ld-linux-x86-64.so.2

# 链接选项
LDFLAGS = -dynamic-linker $(DYNAMIC_LINKER) -lc --strip-all

.PHONY: all clean

all: $(TARGET)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(OBJ): $(SRC) $(INCS) $(ASMS) | $(BUILD_DIR)
	$(FASM) $< $@

$(TARGET): $(OBJ)
	$(LD) $(LDFLAGS) $< -o $@

clean:
	rm -rf $(BUILD_DIR)
