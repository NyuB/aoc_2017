const std = @import("std");
const String = []const u8;
const day_10 = @import("aoc_2017_10.zig");

const MyError = error{
    NotEnoughMemory,
};

const Error = MyError || day_10.Error;

pub fn solvePartOne(input: String, gpa: std.mem.Allocator) Error!u32 {
    var res: u32 = 0;
    for (0..128) |i| {
        const key = gpa.print("{s}-{d}", .{ input, i }) catch return MyError.NotEnoughMemory;
        defer gpa.free(key);
        const hash = try day_10.knotHash(key);
        const bitSet = @popCount(hash);
        res += bitSet;
    }
    return res;
}

const GRID_SIZE = 128;
const NO_GROUP = 0;

fn idx(i: usize, j: usize) usize {
    return i * GRID_SIZE + j;
}

/// Recursive Deep First Walkthrough of the grid
///
/// Try to fill `groups[i,j]` with `group`, stopping when `grid[i,j]` is `false`
fn fill(groups: []u32, grid: []bool, i: usize, j: usize, group: u32) void {
    std.debug.assert(groups.len == GRID_SIZE * GRID_SIZE);
    std.debug.assert(grid.len == GRID_SIZE * GRID_SIZE);
    std.debug.assert(groups[idx(i, j)] == NO_GROUP or groups[idx(i, j)] == group);
    if (groups[idx(i, j)] != NO_GROUP) return;
    if (!grid[idx(i, j)]) return;
    groups[idx(i, j)] = group;
    if (i < GRID_SIZE - 1) {
        fill(groups, grid, i + 1, j, group);
    }
    if (i > 0) {
        fill(groups, grid, i - 1, j, group);
    }
    if (j < GRID_SIZE - 1) {
        fill(groups, grid, i, j + 1, group);
    }
    if (j > 0) {
        fill(groups, grid, i, j - 1, group);
    }
}

pub fn solvePartTwo(input: String, gpa: std.mem.Allocator) Error!u32 {
    var grid: [GRID_SIZE * GRID_SIZE]bool = undefined;
    var groups: [GRID_SIZE * GRID_SIZE]u32 = undefined;
    @memset(&groups, NO_GROUP);

    for (0..GRID_SIZE) |i| {
        const key = gpa.print("{s}-{d}", .{ input, i }) catch return MyError.NotEnoughMemory;
        defer gpa.free(key);
        const hash = try day_10.knotHash(key);
        inline for (0..GRID_SIZE) |j| {
            grid[i * GRID_SIZE + j] = hash & (1 << (127 - j)) != 0;
        }
    }
    var group: u32 = 0;
    for (0..GRID_SIZE) |i| {
        for (0..GRID_SIZE) |j| {
            if (groups[idx(i, j)] == NO_GROUP and grid[idx(i, j)]) {
                group += 1;
                fill(&groups, &grid, i, j, group);
            }
        }
    }
    return group; // The last group id is also the number of groups
}

test "Example Part One" {
    try std.testing.expectEqual(8108, try solvePartOne("flqrgnkx", std.testing.allocator));
}

test "Example Part Two" {
    try std.testing.expectEqual(1242, try solvePartTwo("flqrgnkx", std.testing.allocator));
}
