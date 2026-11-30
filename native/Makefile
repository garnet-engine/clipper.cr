CXX ?= c++
CXXFLAGS ?= -O2 -std=c++17 -fPIC
AR ?= ar
SOURCES = export.cpp $(wildcard vendor/src/*.cpp)
OBJECTS = $(SOURCES:.cpp=.o)
all: libclipper2.a
libclipper2.a: $(OBJECTS)
	$(AR) rcs $@ $^
%.o: %.cpp $(wildcard vendor/include/clipper2/*.h)
	$(CXX) $(CXXFLAGS) -Ivendor/include -c $< -o $@
clean:
	rm -f $(OBJECTS) libclipper2.a
.PHONY: all clean
