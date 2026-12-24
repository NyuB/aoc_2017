const std = @import("std");
const String = []const u8;

pub const Error = error{
    InputItemTooLarge,
    NotANumber,
    TooManyInputs,
    InvalidFormat,
};

fn fillAscending(T: anytype, numbers: []T) void {
    for (numbers, 0..) |*n, i| {
        n.* = @intCast(i);
    }
}

pub fn solvePartOne(input: String, comptime size: usize) Error!u32 {
    comptime {
        std.debug.assert(size >= 2);
    }
    var list: [size]u32 = undefined;
    fillAscending(u32, &list);
    var workBuffer: [size]u32 = undefined;
    var inputsArray: [size]usize = undefined;
    var inputCount: usize = 0;
    {
        var inputsIterator = std.mem.splitScalar(u8, input, ',');
        while (inputsIterator.next()) |i| : (inputCount += 1) {
            if (inputCount >= inputsArray.len) return Error.TooManyInputs;
            const len = std.fmt.parseInt(usize, i, 10) catch return Error.NotANumber;
            if (len > size) return Error.InputItemTooLarge;
            inputsArray[inputCount] = len;
        }
    }
    const inputs = inputsArray[0..inputCount];
    var listIndex: usize = 0;
    var skip: usize = 0;
    for (inputs) |len| {
        for (0..len) |i| {
            const index = (listIndex + i) % list.len;
            workBuffer[len - 1 - i] = list[index];
        }
        for (0..len) |i| {
            const index = (listIndex + i) % list.len;
            list[index] = workBuffer[i];
        }
        listIndex += len + skip;
        listIndex %= list.len;
        skip += 1;
    }
    return list[0] * list[1];
}

fn denseHash(dest: []u8, sparse: []const u8) void {
    const blockSize = 16;
    std.debug.assert(sparse.len == dest.len * blockSize);
    @memset(dest, 0);
    for (0..dest.len) |di| {
        var xor: u8 = 0;
        for (0..blockSize) |li| {
            xor ^= sparse[di * 16 + li];
        }
        dest[di] = xor;
    }
}

fn denseTo128(dense: []u8) u128 {
    std.debug.assert(dense.len <= 16);
    var res: u128 = 0;
    for (0..dense.len) |i| {
        res = res << 8;
        res += dense[i];
    }
    return res;
}

pub fn knotHash(input: String) Error!u128 {
    var list: [256]u8 = undefined;
    fillAscending(u8, &list);
    var workBuffer: [256]u8 = undefined;
    var inputsArray: [256]u8 = undefined;
    const suffix = [_]u8{ 17, 31, 73, 47, 23 };
    if (input.len + suffix.len > inputsArray.len) return Error.TooManyInputs;
    @memcpy(inputsArray[0..input.len], input);
    @memcpy(inputsArray[input.len .. input.len + suffix.len], &suffix);
    const inputs = inputsArray[0 .. input.len + suffix.len];
    var listIndex: usize = 0;
    var skip: usize = 0;
    const nbRounds = 64;
    for (0..nbRounds) |_| {
        for (inputs) |len| {
            for (0..len) |i| {
                const index = (listIndex + i) % list.len;
                workBuffer[len - 1 - i] = list[index];
            }
            for (0..len) |i| {
                const index = (listIndex + i) % list.len;
                list[index] = workBuffer[i];
            }
            listIndex += len + skip;
            listIndex %= list.len;
            skip += 1;
        }
    }
    var dense: [16]u8 = undefined;
    denseHash(&dense, &list);
    return denseTo128(&dense);
}

pub fn solvePartTwo(input: String) Error!u128 {
    return try knotHash(input);
}

test "Example Part One" {
    try std.testing.expectEqual(12, try solvePartOne("3,4,1,5", 5));
}

test "Example Part Two" {
    try std.testing.expectEqual(0xa2582a3a0e66e6e86e3812dcb672a272, try solvePartTwo(""));
    try std.testing.expectEqual(0x33efeb34ea91902bb2f59c9920caa6cd, try solvePartTwo("AoC 2017"));
}

test "Dense hash" {
    var dense: [1]u8 = undefined;
    const sparse = [16]u8{ 65, 27, 9, 1, 4, 3, 40, 50, 91, 7, 6, 0, 2, 5, 68, 22 };
    denseHash(&dense, &sparse);
    const expected = [1]u8{64};
    try std.testing.expectEqualSlices(u8, &expected, &dense);
}
