# GNU makefile for tf2patcher

ifeq ($(OS),Windows_NT)
	PLATFORM ?= windows
else
	PLATFORM ?= linux
endif

ifeq ($(PLATFORM),windows)
	ifeq ($(OS),Windows_NT)
		CC = gcc
		WINDRES = windres
	else
		CC = x86_64-w64-mingw32-gcc
		WINDRES = x86_64-w64-mingw32-windres
	endif
else
	CC = gcc
endif
CFLAGS += -Wall -Wextra -Werror -Wno-unused-parameter -O2 -std=c11

bindir := bin
objdir := obj/$(PLATFORM)
srcdir := src
dirs := $(bindir) $(objdir) $(srcdir)

headers := $(wildcard $(srcdir)/*.h)
sources := $(wildcard $(srcdir)/*.c)
objects := $(sources:$(srcdir)/%.c=$(objdir)/%.o)

appname := tf2patcher
appfile := $(bindir)/$(appname)

TARGET ?= 64

ifeq ($(TARGET),64)
	restarget := pe-x86-64
	cctarget := -m64
else
	restarget := pe-i386
	cctarget := -m32
endif


ifeq ($(OS),Windows_NT)
	RM := del /Q /F
	MKDIR := mkdir
	slashfix = $(subst /,\,$(1)) # callable function for replacing slashes with backslashes
else
	RM := rm -f
	MKDIR := mkdir -p
	slashfix = $(1)
endif

ifeq ($(PLATFORM),windows)
	appfile := $(addsuffix .exe,$(appfile))
	LFLAGS += -lpsapi # for mingw support

	resfilein := $(srcdir)/winres/$(appname).rc
	resfileout := $(objdir)/$(appname).res
endif



all: $(dirs) $(objects) winres
	$(CC) $(cctarget) $(CFLAGS) $(objects) $(resfileout) -o $(appfile) $(LFLAGS)

$(objects): $(objdir)/%.o: $(srcdir)/%.c $(headers)
	$(CC) $(cctarget) $(CFLAGS) -I$(srcdir) -c $< -o $@

$(dirs):
	$(MKDIR) $(call slashfix,$@)


ifeq ($(PLATFORM),windows)
winres: $(resfilein)
	$(WINDRES) --include-dir $(call slashfix,$(srcdir)/winres) --input $(call slashfix,$(resfilein)) --output $(call slashfix,$(resfileout)) --output-format=coff --target=$(restarget)
endif

clean:
	$(RM) $(call slashfix,$(objects)) $(call slashfix,$(appfile)) $(call slashfix,$(resfileout))

.PHONY: all clean winres
