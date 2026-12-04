##-*- makefile -*-############################################################
# Synopsis:    make 
#              make tasks
#              make c-run
#
# Authors:     Detlef Groth, University of Potsdam, Germany
#
###############################################################################

CURRENT_MAKEFILE := $(lastword $(MAKEFILE_LIST))

## argument delegation
ARGS=
FUFILE=Count.fu
CBASENAME=$(shell basename $(FUFILE) .fu)
LBASENAME=$(shell basename $(FUFILE) .fu | tr [:upper:] [:lower:])
CFLAGS=$(shell pkg-config --cflags glib-2.0)
LFLAGS=$(shell pkg-config --libs glib-2.0)
PYCFLAGS=$(shell pkg-config --cflags python3)
PYLFLAGS=$(shell pkg-config --libs python3)
ifeq (, $(shell which dmd 2>/dev/null))
dcom=ldc2
else
dcom=dmd
endif
## default: list existing tasks 
.PHONY: tasks
tasks:  ## list all tasks
	@grep -Eo '^[-a-z0-9]+:.+' $(CURRENT_MAKEFILE) | sed -E 's/:\s+##/\t- /g'
	echo $(LBASENAME)
py-run: ## create and run code translated to python 
	fut -o py/$(LBASENAME).py $(FUFILE)
	python3 py/run-$(LBASENAME).py

pyswig-run: ## create and run code translated to python 
	fut -o pyswig/$(LBASENAME).c $(FUFILE)
	cd pyswig && swig -python -module $(LBASENAME) $(LBASENAME).i                ## create the interface
	cd pyswig && gcc $(CFLAGS) $(PYCFLAGS) -fPIC -c $(LBASENAME).c                            ## compile the FU generated code
	cd pyswig && gcc $(CFLAGS) $(PYCFLAGS)  -fPIC -c $(LBASENAME)_wrap.c -I/usr/include/tcl8.6 ## compile the SWIG generated code
	cd pyswig && gcc $(CFLAGS) $(PYCFLAGS)  -shared $(LBASENAME).o $(LBASENAME)_wrap.o $(LFLAGS) $(PYLFLAGS) -o _$(LBASENAME).so    ## combine both to a Tcl library
	python3 pyswig/run-$(LBASENAME).py

c-run:  ## create and run code translated to C
	fut -o c/$(LBASENAME).c $(FUFILE)
	gcc $(CFLAGS) c/$(LBASENAME).c c/run-$(LBASENAME).c $(LFLAGS) -o bin/$(LBASENAME)-c
	./bin/$(LBASENAME)-c

cpp-run: ## create and run code translated to C++
	fut -o cpp/$(LBASENAME).cpp $(FUFILE)
	g++ -std=c++20 cpp/$(LBASENAME).cpp cpp/run-$(LBASENAME).cpp -o bin/$(LBASENAME)-cpp
	./bin/$(LBASENAME)-cpp

cs-run: ## create and run code translated to C-Sharp
	-rm -rf MainApp
	DOTNET_CLI_TELEMETRY_OPTOUT=1 dotnet new console -n MainApp --no-restore --force
	rm MainApp/Program.cs
	fut -D CSHARP $(FUFILE) -o MainApp/$(LBASENAME).cs
	cp cs/run-count.cs MainApp/
	cd MainApp && DOTNET_CLI_TELEMETRY_OPTOUT=1 dotnet build -c Release
	./MainApp/bin/Release/net10.0/MainApp

d-run:  ## create and run code translated to D-lang
	fut -o d/$(LBASENAME).d $(FUFILE)
	echo "module $(LBASENAME);" > temp
	cat d/$(LBASENAME).d >> temp
	mv temp d/$(LBASENAME).d
	$(dcom) -of=bin/$(LBASENAME)-d d/run-$(LBASENAME).d d/$(LBASENAME).d
	./bin/$(LBASENAME)-d

java-run: ## create and run code translated to Java
	fut -o java/$(CBASENAME).java $(FUFILE)
	javac java/Run$(CBASENAME).java java/$(CBASENAME).java
	java -cp java Run$(CBASENAME)

js-run:  ## create and run code translated to JavaScript
	fut -o js/$(LBASENAME).js $(FUFILE)
	node js/run-$(LBASENAME).js

ts-run: ## create and run code translated to Typescript and the Javascript
	fut -o ts/$(LBASENAME).ts $(FUFILE)
	bun ts/run-$(LBASENAME).ts

swift-run: ## create and run code translated to Swift
	## Download tar.gz: https://www.swift.org/install/linux/debian/12/
	## add /usr/bin folder therein to the PATH
	## swift package init --type executable
	## replace files in Source/swift where sources/swift/swift.swift is the main file
	## we just need the file Package.swift in the root folder of the project
	if [ ! -d "swift/Sources/swift" ]; then mkdir -p swift/Sources/swift ; fi
	fut -o swift/Sources/swift/$(LBASENAME).swift $(FUFILE)
	cp swift/run-$(LBASENAME).swift swift/Sources/swift/swift.swift	
	cd swift && swift build
	cd swift && swift run
	./swift/.build/x86_64-unknown-linux-gnu/debug/swift

tcl-run:  ## create and run code translated to C and then wrapped with Swig as a Tcl library
	fut -o tcl/$(LBASENAME).c $(FUFILE)
	cd tcl && swig -tcl8 -module $(LBASENAME) $(LBASENAME).i                ## create the interface
	cd tcl && gcc $(CFLAGS) -fPIC -c $(LBASENAME).c                            ## compile the FU generated code
	cd tcl && gcc $(CFLAGS) -fPIC -c $(LBASENAME)_wrap.c -I/usr/include/tcl8.6 ## compile the SWIG generated code
	cd tcl && gcc $(CFLAGS) -shared $(LBASENAME).o $(LBASENAME)_wrap.o $(LFLAGS) -o $(LBASENAME).so    ## combine both to a Tcl library
	tclsh tcl/run-count.tcl

r-run:
	fut -o R/$(LBASENAME).c $(FUFILE)
	cd R && swig -r -module $(LBASENAME) $(LBASENAME).i
	cd R && PKG_CPPFLAGS="$(CFLAGS)" PKG_LIBS="$(LFLAGS)" R CMD SHLIB $(LBASENAME)_wrap.c $(LBASENAME).c  -o $(LBASENAME).so
	cd R && Rscript run-$(LBASENAME).R
v-run:
	## example: https://github.com/vlang/v/blob/master/examples/c_interop_wkhtmltopdf.v
	fut -o v/$(LBASENAME).c $(FUFILE)
	cd v && gcc -shared hello.c -o libhello.so
	cd v && LD_LIBRARY_PATH=. v run hello.v
	cd v && LD_LIBRARY_PATH=. v .
	./v/v
	
lua-run: ## library creation using swig
	fut -o lua/$(LBASENAME).c $(FUFILE)
	cd lua && swig -lua -module $(LBASENAME) -o $(LBASENAME)_wrap.c $(LBASENAME).i
	cd lua && gcc $(CFLAGS) -fPIC -I/usr/include/lua5.1 -c  $(LBASENAME)_wrap.c -o $(LBASENAME)_wrap.o
	cd lua && gcc $(CFLAGS) -fPIC -I/usr/include/lua5.1 -c  $(LBASENAME).c -o $(LBASENAME).o
	cd lua && gcc $(CFLAGS) -shared -I/usr/include/lua5.1 -L/usr/lib/x86_64-linux-gnu/  $(LBASENAME)_wrap.o $(LBASENAME).o $(LFLAGS) -o $(LBASENAME).so
	cd lua && nm $(LBASENAME).so | grep PrintList
	cd lua && lua run-$(LBASENAME).lua
octave-run:
	## sudo apt install octave-dev or sudo dnf intall octave-devel
	fut -o octave/$(LBASENAME).c $(FUFILE)
	cd octave && swig -octave -module $(LBASENAME) -o $(LBASENAME)_wrap.cpp $(LBASENAME).i
	cd octave && mkoctfile $(CFLAGS) $(LBASENAME)_wrap.cpp $(LBASENAME).c $(LFLAGS) -o $(LBASENAME)
	cd octave && octave run-$(LBASENAME).m

perl-run:
	fut -o perl/$(LBASENAME).c $(FUFILE)
	cd perl && swig -perl -module $(LBASENAME) -o $(LBASENAME)_wrap.c $(LBASENAME).i
	cd perl && gcc $(CFLAGS) -Doff64_t=__off64_t -fPIC -I/usr/lib64/perl5/CORE -c  $(LBASENAME)_wrap.c -o $(LBASENAME)_wrap.o	
	cd perl && gcc $(CFLAGS) -Doff64_t=__off64_t -fPIC -I/usr/lib64/perl5/CORE -c  $(LBASENAME).c -o $(LBASENAME).o		
	cd perl && gcc $(CFLAGS) -Doff64_t=__off64_t  -shared -I/usr/lib64/perl5/CORE  -L/usr/lib/x86_64-linux-gnu/  $(LBASENAME)_wrap.o $(LBASENAME).o $(LFLAGS) -lperl -o $(LBASENAME).so
	cd perl && nm $(LBASENAME).so | grep PrintList
	cd perl && perl -I. run-count.pl
go-run:
	fut -o go/$(LBASENAME).c $(FUFILE)
	-rm go/go.mod
	cd go && go mod init example.com/count-example
	cd go && go run .

go-swig-run:
	fut -o goswig/sdk/$(LBASENAME).c $(FUFILE)
	cd goswig && make build
	cd goswig && make run
