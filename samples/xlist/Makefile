##-*- makefile -*-############################################################
#
# Copyright (C) 2026 Detlef Groth.
#
# All rights reserved.
#
# Synopsis:    make              - list all tasks
#              make py-run       - fut -> Python
#              make c-run        - fut -> C
#              make cpp-run      - fut -> C++
#              make cs-run       - fut -> C# (dotnet)
#              make d-run        - fut -> D
#              make java-run     - fut -> Java (javac/java -cp)
#              make js-run       - fut -> JavaScript (node)
#              make ts-run       - fut -> TypeScript (bun)
#              make swift-run    - fut -> Swift (swift build/run)
#              make go-run       - fut -> C -> cgo/go run
#              make rust-run     - fut -> C -> Rust FFI / cargo run
#              make py-swig-run  - fut -> C -> Swig -> Python
#              make tcl-swig-run - fut -> C -> Swig -> Tcl
#              make lua-swig-run - fut -> C -> Swig -> Lua
#              make perl-swig-run- fut -> C -> Swig -> Perl
#              make r-swig-run   - fut -> C -> Swig -> R
#              make ruby-swig-run- fut -> C -> Swig -> Ruby
#              make octave-swig-run - fut -> C -> Swig -> Octave
#
# Authors:     Detlef Groth, University of Potsdam, Germany
#
##############################################################################

CURRENT_MAKEFILE := $(lastword $(MAKEFILE_LIST))

## argument delegation
ARGS=
FUFILE=XList.fu
CBASENAME=$(shell basename $(FUFILE) .fu)
LBASENAME=$(shell basename $(FUFILE) .fu | tr [:upper:] [:lower:])
GLIB_CFLAGS=$(shell pkg-config --cflags glib-2.0)
GLIB_LIBS=$(shell pkg-config --libs glib-2.0)
PY_CFLAGS=$(shell pkg-config --cflags python3)
PY_LIBS=$(shell pkg-config --libs python3)
DCOMP=$(shell which ldc2 2>/dev/null || which dmd 2>/dev/null)
## javac (27) and the java runtime (25) come from different JDKs on this machine,
## so compile the classes for the installed runtime - override with
## e.g. `make java-run JAVAC_RELEASE=` if javac and java already match
JAVAC_RELEASE ?= $(shell java -version 2>&1 | sed -nE 's/.*version "1\.([0-9]+).*/\1/p; s/.*version "([0-9]+)\..*/\1/p' | head -1)
## Swig include flags - empty if the headers live in the default include path
TCL_CFLAGS ?= $(shell pkg-config --cflags tcl 2>/dev/null || echo -I/usr/include/tcl8.6)
LUA_CFLAGS ?= $(shell pkg-config --cflags lua 2>/dev/null || echo -I/usr/include/lua5.1)
## perl needs its CORE headers and the off64_t alias glibc only defines with
## _LARGEFILE64_SOURCE (same workaround as samples/count/Makefile)
PERL_CFLAGS ?= $(shell perl -MConfig -e 'print "-I$$Config{archlib}/CORE"')
PERL_DEFS ?= -Doff64_t=__off64_t
PERL_LIBS ?= -lperl
## ruby-devel installs ruby.h under rubyhdrdir/archhdrdir (empty on Fedora,
## /usr/include/ruby-X.Y.Z elsewhere)
RUBY_CFLAGS ?= $(shell ruby -rrbconfig -e 'puts "-I#{RbConfig::CONFIG["rubyhdrdir"]} -I#{RbConfig::CONFIG["rubyarchhdrdir"]}"')

## default: list existing tasks 
.PHONY: tasks
tasks:  ## list all tasks
	@grep -Eo '^[-a-z0-9]+:.+' $(CURRENT_MAKEFILE) | sed -E 's/^([-a-z0-9]+):.*##/\1\t- /'

folders: ## create the output folders
	for folder in bin c cpp cs d go java js ts py py-swig R ruby swift tcl lua perl octave rust; do if [ ! -d $$folder ]; then mkdir -p $$folder ; fi ; done

py-run: folders ## create and run code translated to Python
	fut $(FUFILE) -o py/$(LBASENAME).py
	python3 py/run-$(LBASENAME).py

c-run: folders ## create and run code translated to C
	fut $(FUFILE) -o c/$(LBASENAME).c
	gcc $(GLIB_CFLAGS) c/$(LBASENAME).c c/run-$(LBASENAME).c -o bin/$(LBASENAME)-c $(GLIB_LIBS)
	./bin/$(LBASENAME)-c

cpp-run: folders ## create and run code translated to C++
	fut $(FUFILE) -o cpp/$(LBASENAME).cpp
	g++ -std=c++20 cpp/$(LBASENAME).cpp cpp/run-$(LBASENAME).cpp -o bin/$(LBASENAME)-cpp
	./bin/$(LBASENAME)-cpp

cs-run: folders ## create and run code translated to C# using dotnet
	rm -rf cs/bin cs/obj cs/Program.cs
	DOTNET_CLI_TELEMETRY_OPTOUT=1 dotnet new console -n $(LBASENAME) -o cs --no-restore --force
	rm -f cs/Program.cs
	fut -D CSHARP $(FUFILE) -o cs/$(LBASENAME).cs
	cd cs && DOTNET_CLI_TELEMETRY_OPTOUT=1 dotnet build -c Release
	./cs/bin/Release/*/$(LBASENAME)

test:
	echo "$(DCOMP) d/$(LBASENAME).d d/run-$(LBASENAME).d -of=bin/$(LBASENAME)-d"

d-run: folders ## create and run code translated to D
	fut $(FUFILE) -o d/$(LBASENAME).d
	echo "module $(LBASENAME);" > temp
	cat d/$(LBASENAME).d >> temp
	mv temp d/$(LBASENAME).d
	$(DCOMP) d/$(LBASENAME).d d/run-$(LBASENAME).d -of=bin/$(LBASENAME)-d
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

go-run: folders ## create and run code calling the C code from Go via cgo
	fut $(FUFILE) -o go/$(LBASENAME).c
	cd go && go run .

rust-run: folders ## create and run code calling the C code from Rust via FFI
	fut $(FUFILE) -o rust/$(LBASENAME).c
	mkdir -p rust/src
	cp rust/run-$(LBASENAME).rs rust/src/main.rs
	cd rust && cargo run

py-swig-run: folders ## create a Python module from the C code using Swig
	fut $(FUFILE) -o py-swig/$(LBASENAME).c
	swig -python -module $(LBASENAME) -Ipy-swig -o py-swig/$(LBASENAME)_wrap.c $(LBASENAME).i
	cd py-swig && gcc $(GLIB_CFLAGS) $(PY_CFLAGS) -fPIC -c $(LBASENAME).c
	cd py-swig && gcc $(GLIB_CFLAGS) $(PY_CFLAGS) -fPIC -c $(LBASENAME)_wrap.c
	cd py-swig && gcc -shared $(GLIB_LIBS) $(PY_LIBS) $(LBASENAME).o $(LBASENAME)_wrap.o -o _$(LBASENAME).so
	cd py-swig && python3 run-$(LBASENAME).py

tcl-swig-run: folders ## create a Tcl library from the C code using Swig
	fut $(FUFILE) -o tcl/$(LBASENAME).c
	swig -tcl8 -module $(LBASENAME) -Itcl -o tcl/$(LBASENAME)_wrap.c $(LBASENAME).i
	cd tcl && gcc $(GLIB_CFLAGS) $(TCL_CFLAGS) -fPIC -c $(LBASENAME).c
	cd tcl && gcc $(GLIB_CFLAGS) $(TCL_CFLAGS) -fPIC -c $(LBASENAME)_wrap.c
	cd tcl && gcc -shared $(GLIB_LIBS) $(LBASENAME).o $(LBASENAME)_wrap.o -o $(LBASENAME).so
	tclsh tcl/run-$(LBASENAME).tcl

lua-swig-run: folders ## create a Lua library from the C code using Swig
	fut $(FUFILE) -o lua/$(LBASENAME).c
	swig -lua -module $(LBASENAME) -Ilua -o lua/$(LBASENAME)_wrap.c $(LBASENAME).i
	cd lua && gcc $(GLIB_CFLAGS) $(LUA_CFLAGS) -fPIC -c $(LBASENAME).c
	cd lua && gcc $(GLIB_CFLAGS) $(LUA_CFLAGS) -fPIC -c $(LBASENAME)_wrap.c
	cd lua && gcc -shared $(GLIB_LIBS) $(LBASENAME).o $(LBASENAME)_wrap.o -o $(LBASENAME).so
	cd lua && lua run-$(LBASENAME).lua

perl-swig-run: folders ## create a Perl library from the C code using Swig
	fut $(FUFILE) -o perl/$(LBASENAME).c
	swig -perl5 -module $(LBASENAME) -Iperl -outdir perl -o perl/$(LBASENAME)_wrap.c $(LBASENAME).i
	cd perl && gcc $(GLIB_CFLAGS) $(PERL_CFLAGS) $(PERL_DEFS) -fPIC -c $(LBASENAME).c
	cd perl && gcc $(GLIB_CFLAGS) $(PERL_CFLAGS) $(PERL_DEFS) -fPIC -c $(LBASENAME)_wrap.c
	cd perl && gcc -shared $(GLIB_LIBS) $(LBASENAME).o $(LBASENAME)_wrap.o $(PERL_LIBS) -o $(LBASENAME).so
	cd perl && perl -I. run-$(LBASENAME).pl

r-swig-run: folders ## create an R library from the C code using Swig
	fut $(FUFILE) -o R/$(LBASENAME).c
	swig -r -module $(LBASENAME) -IR -outdir R -o R/$(LBASENAME)_wrap.c $(LBASENAME).i
	cd R && PKG_CPPFLAGS="$(GLIB_CFLAGS)" PKG_LIBS="$(GLIB_LIBS)" R CMD SHLIB $(LBASENAME).c $(LBASENAME)_wrap.c -o $(LBASENAME).so
	cd R && Rscript run-$(LBASENAME).R

ruby-swig-run: folders ## create a Ruby library from the C code using Swig
	fut $(FUFILE) -o ruby/$(LBASENAME).c
	swig -ruby -module $(LBASENAME) -Iruby -o ruby/$(LBASENAME)_wrap.c $(LBASENAME).i
	cd ruby && gcc $(GLIB_CFLAGS) $(RUBY_CFLAGS) -fPIC -c $(LBASENAME).c
	cd ruby && gcc $(GLIB_CFLAGS) $(RUBY_CFLAGS) -fPIC -c $(LBASENAME)_wrap.c
	cd ruby && gcc -shared $(GLIB_LIBS) $(LBASENAME).o $(LBASENAME)_wrap.o -o $(LBASENAME).so
	cd ruby && ruby run-$(LBASENAME).rb

octave-swig-run: folders ## create an Octave library from the C code using Swig
	fut $(FUFILE) -o octave/$(LBASENAME).c
	swig -octave -module $(LBASENAME) -Ioctave -o octave/$(LBASENAME)_wrap.cpp $(LBASENAME).i
	cd octave && mkoctfile $(GLIB_CFLAGS) $(LBASENAME).c $(LBASENAME)_wrap.cpp -o $(LBASENAME) $(GLIB_LIBS)
	cd octave && octave -q run-$(LBASENAME).m
