//! By convention, root.zig is the root source file when making a package.
pub const aoc_2017_01 = @import("aoc_2017_01.zig");
test {
    @import("std").testing.refAllDecls(@This());
}
