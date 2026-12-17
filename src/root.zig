//! By convention, root.zig is the root source file when making a package.
pub const aoc_2017_01 = @import("aoc_2017_01.zig");
pub const aoc_2017_02 = @import("aoc_2017_02.zig");
pub const aoc_2017_03 = @import("aoc_2017_03.zig");
pub const aoc_2017_04 = @import("aoc_2017_04.zig");
test {
    @import("std").testing.refAllDecls(@This());
}
