CC     = gcc
CCFLAG = -Wall -Wextra -std=c17

LD     = gcc
LDFLAG = -s

SOURCE_SHELL = $(wildcard shell/src/*.c)
OBJECT_SHELL = $(patsubst shell/src/%.c,build/shell/%.o,$(SOURCE_SHELL))
TARGET_SHELL = build/shell.elf

all: $(TARGET_SHELL)

build/shell/%.o: shell/src/%.c
	@mkdir -p $(dir $@)
	@echo "   CC   $<"
	@$(CC) $(CCFLAG) -I shell/src/ -o $@ -c $<

$(TARGET_SHELL): $(OBJECT_SHELL)
	@mkdir -p $(dir $(TARGET_SHELL))
	@echo "   LD   $(OBJECT_SHELL)"
	@$(LD) $(LDFLAG) -o $(TARGET_SHELL) $(OBJECT_SHELL)

run-shell: $(TARGET_SHELL)
	./$(TARGET_SHELL)

clean:
	rm -f $(TARGET_SHELL) $(OBJECT_SHELL)

.PHONY: all run-shell clean