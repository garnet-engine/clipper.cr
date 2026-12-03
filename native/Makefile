SOURCES = export.cpp $(wildcard vendor/src/*.cpp)
HEADERS = $(wildcard vendor/include/clipper2/*.h)
ifeq ($(OS),Windows_NT)
# Crystal on Windows links with MSVC's link.exe and the dynamic CRT, so build
# with cl.exe (from a Developer Command Prompt or vcvars). Options use the
# dash form so MSYS make does not rewrite them as paths.
OBJECTS = $(SOURCES:.cpp=.obj)
all: clipper2.lib
clipper2.lib: $(OBJECTS)
	lib -nologo -OUT:$@ $^
%.obj: %.cpp $(HEADERS)
	cl -nologo -O2 -std:c++17 -EHsc -MD -Ivendor/include -c $< -Fo$@
clean:
	rm -f $(OBJECTS) clipper2.lib
else
CXX ?= c++
CXXFLAGS ?= -O2 -std=c++17 -fPIC
AR ?= ar
OBJECTS = $(SOURCES:.cpp=.o)
all: libclipper2.a
libclipper2.a: $(OBJECTS)
	$(AR) rcs $@ $^
%.o: %.cpp $(HEADERS)
	$(CXX) $(CXXFLAGS) -Ivendor/include -c $< -o $@
clean:
	rm -f $(OBJECTS) libclipper2.a
endif
.PHONY: all clean
