require "spec"
require "../src/clipper"

it "performs typed Boolean operations and returns caller-owned paths" do
  a = Clipper::Paths.new([[{0.0, 0.0}, {10.0, 0.0}, {10.0, 10.0}, {0.0, 10.0}]])
  b = Clipper::Paths.new([[{5.0, 0.0}, {15.0, 0.0}, {15.0, 10.0}, {5.0, 10.0}]])
  result = a.combine(b, :intersection)
  result.to_a.flatten.map(&.[0]).min.should eq(5)
  result.to_a.flatten.map(&.[0]).max.should eq(10)
  result.to_a.clear
  result.to_a.size.should eq(1)
  a.combine(a, :difference).to_a.should be_empty
  expect_raises(ArgumentError) { a.combine(b, :union, precision: 9) }
  expect_raises(ArgumentError) { Clipper::Paths.new([[{Float64::NAN, 0.0}]]) }
end

it "offsets and triangulates polygon geometry" do
  square = Clipper::Paths.new([[{0.0, 0.0}, {10.0, 0.0}, {10.0, 10.0}, {0.0, 10.0}]])
  square.offset(2, join: :miter).to_a.flatten.map(&.[0]).min.should eq(-2)
  square.triangulate.to_a.all? { |p| p.size == 3 }.should be_true
end

it "distinguishes collapsed offsets and validates empty input precision" do
  square = Clipper::Paths.new([[{0.0, 0.0}, {10.0, 0.0}, {10.0, 10.0}, {0.0, 10.0}]])
  square.offset(-6).to_a.should be_empty
  empty = Clipper::Paths.new([] of Array(Clipper::Point))
  expect_raises(ArgumentError) { empty.triangulate(precision: 9) }
  100.times { square.combine(square, :difference).to_a.should be_empty }
end
