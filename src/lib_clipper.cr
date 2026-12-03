{% if flag?(:darwin) %}
  @[Link(ldflags: "#{__DIR__}/../native/libclipper2.a")]
  @[Link("c++")]
{% elsif flag?(:win32) %}
  @[Link(ldflags: "#{__DIR__}/../native/clipper2.lib")]
{% else %}
  @[Link(ldflags: "#{__DIR__}/../native/libclipper2.a -lstdc++")]
{% end %}
lib LibClipper
  fun version = Version : UInt8*
  fun dispose_array = DisposeArrayD(data : Float64**)
  fun boolean_op = SafeBooleanOpD(operation : UInt8, rule : UInt8, subjects : Float64*, open_subjects : Float64*, clips : Float64*, result : Float64**, open_result : Float64**, precision : Int32, preserve_collinear : Bool, reverse_solution : Bool) : Int32
  fun inflate = SafeInflatePathsD(paths : Float64*, delta : Float64, join : UInt8, ends : UInt8, precision : Int32, miter_limit : Float64, arc_tolerance : Float64, reverse_solution : Bool, result : Float64**) : Int32
  fun triangulate = SafeTriangulateD(paths : Float64*, precision : Int32, delaunay : Bool) : Float64*
end
