// Windows-only wrapper around the unmodified vendored triangulation source.
//
// Upstream's triangulation throws string literals (`throw "oops"`). Under MSVC
// a thrown `const char*` references the `void*` catchable-type descriptors
// (`??_R0PEAX@8`, `_CT??_R0PEAX@88`), which Crystal's win32 runtime also
// defines as strong symbols, so the final link fails with LNK2005. Every
// header the source needs is included first; then each `throw <literal>`
// becomes `throw (ClipperTriangulationError) <literal>`, a functional cast
// that throws a class type instead. export.cpp catches all exceptions.
#include <stdexcept>
#include "clipper2/clipper.h"
#include "clipper2/clipper.triangulation.h"

struct ClipperTriangulationError : std::runtime_error {
  ClipperTriangulationError(const char* message) : std::runtime_error(message) {}
};

#define throw throw (::ClipperTriangulationError)
#include "vendor/src/clipper.triangulation.cpp"
#undef throw
