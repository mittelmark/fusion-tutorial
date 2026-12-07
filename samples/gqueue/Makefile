#-*- makefile -*-############################################################
#
# Copyright (C) 2026 Detlef Groth.
#
# All rights reserved.
#
# Synopsis:    make              - list all tasks
#              make py-run       - fut -> Python
#              make c-run        - fut -> C  (DISABLED: see note below)
#              make cpp-run      - fut -> C++
#              make cs-run       - fut -> C# (dotnet)
#              make d-run        - fut -> D
#              make java-run     - fut -> Java (javac/java -cp)
#              make js-run       - fut -> JavaScript (node)
#              make ts-run       - fut -> TypeScript (bun)
#              make swift-run    - fut -> Swift (swift build/run)
#
#   Queue<string> maps to a native container in every high-level target
#   (std::queue, ArrayDeque, collections.deque, ...). The C target is
#   transpiled to a GLib GQueue, but the C output fut currently emits for
#   GQueue is broken (conflicting typedef + body reads the glib layout) -
#   see the note at the bottom. c-run is listed but disabled until that
#   transpiler bug is fixed upstream.
#
# Authors:     Detlef Groth, University of Potsdam, Germany
#
##############################################################################

CURRENT_MAKEFILE := $(lastword $(MAKEFILE_LIST))

## argument delegation
ARGS=
FUFILE=GQueue.fu
CBASENAME=$(shell basename $(FUFILE) .fu)
LBASENAME=$(shell basename $(FUFILE) .fu | tr [:upper:] [:lower:])
GLIB_CFLAGS=$(shell pkg-config --cflags glib-2.0)
GLIB_LIBS=$(shell pkg-config --libs glib-2.0)
## javac and the java runtime may come from different JDKs on this machine
JAVAC_RELEASE ?= $(shell java -version 2>&1 | sed -nE 's/.*version "1\.([0-9]+).*/\1/p; s/.*version "([0-9]+)\..*/\1/p' | head -1)

## default: list existing tasks
.PHONY: tasks
tasks:  ## list all tasks
	@grep -Eo '^[-a-z0-9]+:.+' $(CURRENT_MAKEFILE) | sed -E 's/^([-a-z0-9]+):.*##/\1\t- /'

folders: ## create the output folders
	for folder in bin c cpp cs d go java js ts py swift; do if [ ! -d $$folder ]; then mkdir -p $$folder ; fi ; done

py-run: folders ## create and run code translated to Python
	fut $(FUFILE) -o py/$(LBASENAME).py
	python3 py/run-$(LBASENAME).py

c-run: folders ## create and run code translated to C (DISABLED - see note)
	@echo "c-run is disabled: the C output fut emits for GLib GQueue does not"
	@echo "compile (conflicting 'typedef struct GQueue GQueue' + body that reads"
	@echo "the glib layout). See the note at the bottom of this Makefile."
	@exit 1

cpp-run: folders ## create and run code translated to C++
	fut -D CPP $(FUFILE) -o cpp/$(LBASENAME).cpp
	g++ -std=c++20 cpp/$(LBASENAME).cpp cpp/run-$(LBASENAME).cpp -o bin/$(LBASENAME)-cpp
	./bin/$(LBASENAME)-cpp

cs-run: folders ## create and run code translated to C# using dotnet
	rm -rf cs/bin cs/obj cs/Program.cs
	DOTNET_CLI_TELEMETRY_OPTOUT=1 dotnet new console -n $(LBASENAME) -o cs --no-restore --force
	rm -f cs/Program.cs
	fut -D CSHARP $(FUFILE) -o cs/$(LBASENAME).cs
	cd cs && DOTNET_CLI_TELEMETRY_OPTOUT=1 dotnet build -c Release
	./cs/bin/Release/*/$(LBASENAME)

d-run: folders ## create and run code translated to D
	fut $(FUFILE) -o d/$(LBASENAME).d
	echo "module $(LBASENAME);" > temp
	cat d/$(LBASENAME).d >> temp
	mv temp d/$(LBASENAME).d
	dmd -of=bin/$(LBASENAME)-d d/run-$(LBASENAME).d d/$(LBASENAME).d
	./bin/$(LBASENAME)-d

java-run: folders ## create and run code translated to Java
	fut $(FUFILE) -o java/$(CBASENAME).java
	javac $(if $(JAVAC_RELEASE),--release $(JAVAC_RELEASE)) java/Run$(CBASENAME).java java/$(CBASENAME).java
	java -cp java Run$(CBASENAME)

js-run: folders ## create and run code translated to JavaScript
	fut $(FUFILE) -o js/$(LBASENAME).js
	node js/run-$(LBASENAME).js

ts-run: folders ## create and run code translated to Typescript using bun
	fut $(FUFILE) -o ts/$(LBASENAME).ts
	bun ts/run-$(LBASENAME).ts

swift-run: folders ## create and run code translated to Swift
	mkdir -p swift/Sources/$(LBASENAME)
	fut -o swift/Sources/$(LBASENAME)/$(LBASENAME).swift $(FUFILE)
	cp swift/run-$(LBASENAME).swift swift/Sources/$(LBASENAME)/
	cd swift && swift build
	cd swift && swift run $(LBASENAME)

# ---------------------------------------------------------------------------
# NOTE on c-run / the C (and therefore SWIG, Go, Rust) targets:
#
#   `fut GQueue.fu -o gqueue.c` emits a header that does
#       #include <glib.h>
#       typedef struct GQueue GQueue;      /* opaque */
#   while glib.h already defines GQueue as `struct _GQueue` - so the two
#   definitions conflict and the C does not compile. The body additionally
#   reads `q->length` and calls `g_queue_peek_head(q)`, i.e. it assumes the
#   real glib layout that the opaque typedef does not provide.
#
#   Until that C-backend bug is fixed upstream (fusionlanguage/fut), the
#   targets that build the generated C are all unavailable: c-run, and the
#   SWIG/Go/Rust wrappers. The 9 high-level targets above use native
#   containers and are unaffected.
# ---------------------------------------------------------------------------
