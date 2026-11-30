require "./lib_clipper"

module Clipper
  alias Point = Tuple(Float64, Float64)
  enum Operation
    Intersection = 1
    Union
    Difference
    Xor
  end
  enum FillRule
    EvenOdd
    NonZero
    Positive
    Negative
  end
  enum Join
    Square
    Bevel
    Round
    Miter
  end
  enum Ends
    Polygon
    Joined
    Butt
    Square
    Round
  end

  class Error < Exception
  end

  def self.version : String
    String.new(LibClipper.version)
  end

  # Immutable copied polygons. All native result allocations are consumed and
  # released inside each operation; public methods never expose native buffers.
  class Paths
    @paths : Array(Array(Point))
    LIMIT = 1_000_000

    def initialize(paths : Enumerable(Enumerable(Point)))
      count = 0
      @paths = paths.map do |path|
        points = path.to_a.dup
        count += points.size + 1
        raise ArgumentError.new("Polygon input limit exceeded") if count > LIMIT
        raise ArgumentError.new("Polygon coordinates must be finite") unless points.all? { |p| p.all?(&.finite?) }
        points
      end.to_a
    end

    def to_a : Array(Array(Point))
      @paths.map(&.dup)
    end

    private def encode(precision, margin = 0.0)
      raise ArgumentError.new("Precision must be within -8..8") unless -8 <= precision <= 8
      scale = 10.0**precision
      # Stay below Clipper2's degradation range and leave arithmetic headroom.
      bound = 1e12/scale
      data = [0.0, @paths.size.to_f64]
      @paths.each do |path|
        data << path.size.to_f64 << 0.0
        path.each do |point|
          raise ArgumentError.new("Polygon coordinate range exceeded") unless point.all? { |v| v.abs + margin <= bound }
          data << point[0] << point[1]
        end
      end
      data[0] = data.size.to_f64
      data
    end

    protected def encoded(precision)
      encode(precision)
    end

    private def consume(pointer : Pointer(Float64)) : Paths
      return Paths.new([] of Array(Point)) if pointer.null?
      begin
        size = pointer[0].to_i64
        count = pointer[1].to_i64
        raise Error.new("Clipper2 output limit exceeded") unless 2 <= size <= LIMIT*4 && 0 <= count <= LIMIT
        offset = 2_i64
        result = [] of Array(Point)
        count.times do
          raise Error.new("Invalid Clipper2 output") unless offset + 2 <= size
          length = pointer[offset].to_i64
          offset += 2
          raise Error.new("Invalid Clipper2 output") unless length >= 0 && offset + 2*length <= size
          points = Array(Point).new(length.to_i) do
            point = {pointer[offset], pointer[offset + 1]}
            offset += 2
            point
          end
          result << points
        end
        Paths.new(result)
      ensure
        LibClipper.dispose_array(pointerof(pointer))
      end
    end

    def combine(other : Paths, operation : Operation, rule : FillRule = FillRule::NonZero, precision : Int32 = 6) : Paths
      subjects, clips = encode(precision), other.encoded(precision)
      status = LibClipper.boolean_op(operation.value.to_u8, rule.value.to_u8, subjects.to_unsafe, Pointer(Float64).null, clips.to_unsafe, out result, out open_result, precision, true, false)
      raise Error.new("Clipper2 Boolean operation failed (#{status})") unless status == 0
      begin
        consume(result)
      ensure
        LibClipper.dispose_array(pointerof(open_result)) unless open_result.null?
      end
    end

    def offset(delta : Number, join : Join = Join::Round, ends : Ends = Ends::Polygon, precision : Int32 = 6, miter_limit : Float64 = 2.0, arc_tolerance : Float64 = 0.01) : Paths
      delta = delta.to_f64
      raise ArgumentError.new("Invalid polygon offset parameters") unless delta.finite? && miter_limit.finite? && miter_limit >= 1 && arc_tolerance.finite? && arc_tolerance > 0
      margin = delta.abs*miter_limit + arc_tolerance
      raise ArgumentError.new("Offset range exceeded") unless margin.finite?
      data = encode(precision, margin)
      # The C export accepts arc tolerance in its scaled integer coordinates.
      status = LibClipper.inflate(data.to_unsafe, delta, join.value.to_u8, ends.value.to_u8, precision, miter_limit, arc_tolerance*10.0**precision, false, out result)
      raise Error.new("Clipper2 offset failed (#{status})") unless status == 0
      consume(result)
    end

    def triangulate(precision : Int32 = 6, delaunay : Bool = true) : Paths
      data = encode(precision)
      return Paths.new([] of Array(Point)) if @paths.empty?
      result = LibClipper.triangulate(data.to_unsafe, precision, delaunay)
      raise Error.new("Clipper2 triangulation failed") if result.null?
      consume(result)
    end
  end
end
