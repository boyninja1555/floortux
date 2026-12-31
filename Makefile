CC     = gcc
CCFLAG = -Wall -Wextra -std=c++23

LD     = gcc
LDFLAG = -s

LIB_SHELL    = -lstdc++ -lfloorcfg
SOURCE_SHELL = $(wildcard shell/src/*.cpp)
OBJECT_SHELL = $(patsubst shell/src/%.cpp,build/shell/%.o,$(SOURCE_SHELL))
TARGET_SHELL = build/shell.elf

all: $(TARGET_SHELL)

build/shell/%.o: shell/src/%.cpp
	@mkdir -p $(dir $@)
	@echo "   CC   $<"
	@$(CC) $(CCFLAG) -I shell/src/ -I floorcfg/ -o $@ -c $<

$(TARGET_SHELL): $(OBJECT_SHELL)
	@mkdir -p $(dir $(TARGET_SHELL))
	@echo "   LD   $(OBJECT_SHELL)"
	@$(LD) $(LDFLAG) -L lib/ -o $(TARGET_SHELL) $(OBJECT_SHELL) $(LIB_SHELL)

run-shell: $(TARGET_SHELL)
	./$(TARGET_SHELL)

clean:
	rm -f $(TARGET_SHELL) $(OBJECT_SHELL)

.PHONY: all run-shell clean