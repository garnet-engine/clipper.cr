// Geometry remains upstream. Contain C++ exceptions at the FFI boundary.
#include "clipper2/clipper.h"

#include "clipper2/clipper.export.h"
using namespace Clipper2Lib;

extern "C" int SafeBooleanOpD(uint8_t operation, uint8_t rule,
    CPathsD subjects, CPathsD open_subjects, CPathsD clips,
    CPathsD& result, CPathsD& open_result, int precision,
    bool preserve_collinear, bool reverse_solution) noexcept {
  result = nullptr;
  open_result = nullptr;
  try {
    return BooleanOpD(operation, rule, subjects, open_subjects, clips,
      result, open_result, precision, preserve_collinear, reverse_solution);
  } catch (...) {
    DisposeArrayD(result);
    DisposeArrayD(open_result);
    result = open_result = nullptr;
    return -100;
  }
}

extern "C" int SafeInflatePathsD(CPathsD paths, double delta,
    uint8_t join, uint8_t ends, int precision, double miter_limit,
    double arc_tolerance, bool reverse_solution, CPathsD& result) noexcept {
  result = nullptr;
  try {
    result = InflatePathsD(paths, delta, join, ends, precision, miter_limit,
      arc_tolerance, reverse_solution);
    return 0;
  } catch (...) { return -100; }
}

extern "C" CPathsD SafeTriangulateD(CPathsD paths, int precision,
    bool delaunay) noexcept {
  try { return TriangulateD(paths, precision, delaunay); }
  catch (...) { return nullptr; }
}
