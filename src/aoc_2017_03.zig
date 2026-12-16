const std = @import("std");
const String = []const u8;

const Error = error{
    NotANumber,
    NotEnoughMemory,
};

pub fn solvePartOne(input: String) Error!u32 {
    const target = std.fmt.parseInt(u32, input, 10) catch return Error.NotANumber;

    var n: u32 = 1;
    var side: u32 = 1;
    var nextSideN: u32 = 1;

    //      j
    //    ----->
    //   |
    // i |
    //   v
    var i: i32 = 0;
    var j: i32 = 0;
    while (n != target) {
        const distanceToNextSideN = nextSideN - n;
        if (distanceToNextSideN == 0) {
            side += 2;
            nextSideN = n + (side * 4 - 4);
            j += 1;
        } else if (distanceToNextSideN <= (side - 1)) {
            // last side, move right
            j += 1;
        } else if (distanceToNextSideN <= 2 * (side - 1)) {
            // third side, move down
            i += 1;
        } else if (distanceToNextSideN <= 3 * (side - 1)) {
            // second side, move left
            j -= 1;
        } else {
            // first side, move up
            i -= 1;
        }
        n += 1;
    }
    return @abs(i) + @abs(j);
}

/// A negative-indexable square grid
///
/// Dimensioned by the provided underlying buffer
///
/// Center at (0,0)
const Grid = struct {
    _grid: []align(1) ?u32,
    _side: usize,

    fn init(buffer: []u8) Grid {
        const grid = std.mem.bytesAsSlice(?u32, buffer);
        @memset(grid, null);
        const gridLenFloat: f32 = @floatFromInt(grid.len);
        const gridSide: usize = @intFromFloat(@sqrt(gridLenFloat));
        return .{ ._grid = grid, ._side = gridSide };
    }

    inline fn index(self: Grid, i: i32, j: i32) usize {
        const halfSide = self._side / 2;
        const ui = @as(usize, @intCast(i + @as(i32, @intCast(halfSide))));
        const uj = @as(usize, @intCast(j + @as(i32, @intCast(halfSide))));
        return ui * self._side + uj;
    }

    fn get(self: Grid, i: i32, j: i32) Error!u32 {
        const idx = self.index(i, j);
        if (idx >= self._grid.len) return Error.NotEnoughMemory;
        return self._grid[idx] orelse 0;
    }

    fn set(self: *Grid, i: i32, j: i32, value: u32) Error!void {
        const idx = self.index(i, j);
        if (idx >= self._grid.len) return Error.NotEnoughMemory;
        self._grid[idx] = value;
    }
};

pub fn solvePartTwo(input: String, workBuffer: []u8) Error!u32 {
    var grid = Grid.init(workBuffer);
    const target = std.fmt.parseInt(u32, input, 10) catch return Error.NotANumber;
    try grid.set(0, 0, 1);

    var n: u32 = 1;
    var value: u32 = 1;
    var side: u32 = 1;
    var nextSideN: u32 = 1;

    //      j
    //    ----->
    //   |
    // i |
    //   v
    var i: i32 = 0;
    var j: i32 = 0;
    while (value <= target) {
        const distanceToNextSideN = nextSideN - n;
        if (distanceToNextSideN == 0) {
            side += 2;
            nextSideN = n + (side * 4 - 4);
            j += 1;
        } else if (distanceToNextSideN <= (side - 1)) {
            // last side, move right
            j += 1;
        } else if (distanceToNextSideN <= 2 * (side - 1)) {
            // third side, move down
            i += 1;
        } else if (distanceToNextSideN <= 3 * (side - 1)) {
            // second side, move left
            j -= 1;
        } else {
            // first side, move up
            i -= 1;
        }
        n += 1;
        value = 0;

        value += try grid.get(i, j + 1);
        value += try grid.get(i, j - 1);
        value += try grid.get(i + 1, j);
        value += try grid.get(i - 1, j);

        value += try grid.get(i - 1, j - 1);
        value += try grid.get(i - 1, j + 1);
        value += try grid.get(i + 1, j - 1);
        value += try grid.get(i + 1, j + 1);

        try grid.set(i, j, value);
    }
    return value;
}

test "Example part One" {
    try std.testing.expectEqual(3, try solvePartOne("12"));
    try std.testing.expectEqual(2, try solvePartOne("23"));
    try std.testing.expectEqual(31, try solvePartOne("1024"));
}

test "Example part Two" {
    var buffer: [2000]u8 = undefined;
    try std.testing.expectEqual(10, try solvePartTwo("5", &buffer));
}
