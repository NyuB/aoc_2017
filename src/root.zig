//! By convention, root.zig is the root source file when making a package.
pub const aoc_2017_01 = @import("aoc_2017_01.zig");
pub const aoc_2017_02 = @import("aoc_2017_02.zig");
pub const aoc_2017_03 = @import("aoc_2017_03.zig");
pub const aoc_2017_04 = @import("aoc_2017_04.zig");
pub const aoc_2017_05 = @import("aoc_2017_05.zig");
pub const aoc_2017_06 = @import("aoc_2017_06.zig");
pub const aoc_2017_07 = @import("aoc_2017_07.zig");
pub const aoc_2017_08 = @import("aoc_2017_08.zig");
pub const aoc_2017_09 = @import("aoc_2017_09.zig");
pub const aoc_2017_10 = @import("aoc_2017_10.zig");
pub const aoc_2017_11 = @import("aoc_2017_11.zig");
pub const aoc_2017_12 = @import("aoc_2017_12.zig");
pub const aoc_2017_13 = @import("aoc_2017_13.zig");
pub const aoc_2017_14 = @import("aoc_2017_14.zig");
pub const aoc_2017_15 = @import("aoc_2017_15.zig");
pub const aoc_2017_16 = @import("aoc_2017_16.zig");
test {
    @import("std").testing.refAllDecls(@This());
}
