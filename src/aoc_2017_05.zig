const std = @import("std");
const String = []const u8;

const Error = error{
    NotEnoughMemory,
    NotANumber,
};

fn countLines(input: String) usize {
    var lines = std.mem.splitScalar(u8, input, '\n');
    var res: usize = 0;
    while (lines.next()) |_| {
        res += 1;
    }
    return res;
}

pub fn solvePartOne(input: String, memory: []u8) Error!u32 {
    var fba = std.heap.FixedBufferAllocator.init(memory);
    defer fba.reset();
    var jumps = fba.allocator().alloc(i32, countLines(input)) catch return Error.NotEnoughMemory;
    {
        var lines = std.mem.splitScalar(u8, input, '\n');
        var i: usize = 0;
        while (lines.next()) |line| : (i += 1) {
            const offset = std.fmt.parseInt(i32, line, 10) catch return Error.NotANumber;
            jumps[i] = offset;
        }
    }

    var position: i128 = 0;
    var steps: u32 = 0;
    while (position >= 0 and position < jumps.len) : (steps += 1) {
        const aux: usize = @intCast(position);
        position += jumps[aux];
        jumps[aux] += 1;
    }

    return steps;
}

pub fn solvePartTwo(input: String, memory: []u8) Error!u32 {
    var fba = std.heap.FixedBufferAllocator.init(memory);
    defer fba.reset();
    var jumps = fba.allocator().alloc(i32, countLines(input)) catch return Error.NotEnoughMemory;
    {
        var lines = std.mem.splitScalar(u8, input, '\n');
        var i: usize = 0;
        while (lines.next()) |line| : (i += 1) {
            const offset = std.fmt.parseInt(i32, line, 10) catch return Error.NotANumber;
            jumps[i] = offset;
        }
    }

    var position: i128 = 0;
    var steps: u32 = 0;
    while (position >= 0 and position < jumps.len) : (steps += 1) {
        const aux: usize = @intCast(position);
        position += jumps[aux];
        if (jumps[aux] >= 3) {
            jumps[aux] -= 1;
        } else jumps[aux] += 1;
    }

    return steps;
}

test "Example Part One" {
    var memory: [1024]u8 = undefined;
    try std.testing.expectEqual(5, try solvePartOne(@embedFile("tests/05.txt"), &memory));
}

test "Example Part Two" {
    var memory: [1024]u8 = undefined;
    try std.testing.expectEqual(10, try solvePartTwo(@embedFile("tests/05.txt"), &memory));
}
