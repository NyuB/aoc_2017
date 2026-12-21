const std = @import("std");
const String = []const u8;

const Error = error{
    NotEnoughMemory,
    NotANumber,
};

fn countItems(input: String) usize {
    var numbers = std.mem.splitScalar(u8, input, '\t');
    var res: usize = 0;
    while (numbers.next()) |_| {
        res += 1;
    }
    return res;
}

fn indexOfState(state: []u32, passed: [][]u32) ?usize {
    for (passed, 0..) |p, i| {
        if (std.mem.eql(u32, state, p)) return i;
    }
    return null;
}

fn repartition(n: usize, value: u32) u32 {
    return @intCast(value / n);
}

fn updateState(state: []u32) void {
    std.debug.assert(state.len > 0);
    const maxIndex = std.mem.indexOfMax(u32, state);
    const maxValue = state[maxIndex];
    state[maxIndex] = 0;
    const each: u32 = repartition(state.len, maxValue);
    var rem: u32 = @intCast(maxValue % state.len);
    for (0..state.len) |i| {
        state[(maxIndex + i + 1) % state.len] += each;
        if (rem > 0) {
            state[(maxIndex + i + 1) % state.len] += 1;
            rem -= 1;
        }
    }
}

pub fn solvePartOne(input: String, memory: []u8) Error!u32 {
    var fba = std.heap.FixedBufferAllocator.init(memory);
    defer fba.reset();
    const itemCount = countItems(input);
    var currentState = fba.allocator().alloc(u32, itemCount) catch return Error.NotEnoughMemory;
    {
        var numbers = std.mem.splitScalar(u8, input, '\t');
        var i: usize = 0;
        while (numbers.next()) |n| : (i += 1) {
            currentState[i] = std.fmt.parseInt(u32, n, 10) catch return Error.NotANumber;
        }
    }
    var passedState = std.ArrayList([]u32).empty;
    var steps: u32 = 0;
    while (indexOfState(currentState, passedState.items) == null) {
        steps += 1;
        passedState.append(fba.allocator(), currentState) catch return Error.NotEnoughMemory;
        currentState = fba.allocator().alloc(u32, itemCount) catch return Error.NotEnoughMemory;
        @memcpy(currentState, passedState.last() orelse unreachable);
        updateState(currentState);
    }

    return steps;
}

pub fn solvePartTwo(input: String, memory: []u8) Error!u32 {
    var fba = std.heap.FixedBufferAllocator.init(memory);
    defer fba.reset();
    const itemCount = countItems(input);
    var currentState = fba.allocator().alloc(u32, itemCount) catch return Error.NotEnoughMemory;
    {
        var numbers = std.mem.splitScalar(u8, input, '\t');
        var i: usize = 0;
        while (numbers.next()) |n| : (i += 1) {
            currentState[i] = std.fmt.parseInt(u32, n, 10) catch return Error.NotANumber;
        }
    }
    var passedState = std.ArrayList([]u32).empty;
    var steps: u32 = 0;
    var loopIndex = indexOfState(currentState, passedState.items);
    while (loopIndex == null) : (loopIndex = indexOfState(currentState, passedState.items)) {
        steps += 1;
        passedState.append(fba.allocator(), currentState) catch return Error.NotEnoughMemory;
        currentState = fba.allocator().alloc(u32, itemCount) catch return Error.NotEnoughMemory;
        @memcpy(currentState, passedState.last() orelse unreachable);
        updateState(currentState);
    }

    return steps - @as(u32, (@intCast(loopIndex orelse unreachable)));
}

test "Example Part One" {
    var memory: [1024]u8 = undefined;
    try std.testing.expectEqual(5, try solvePartOne("0\t2\t7\t0", &memory));
}

test "Example Part Two" {
    var memory: [1024]u8 = undefined;
    try std.testing.expectEqual(4, try solvePartTwo("0\t2\t7\t0", &memory));
}
