const std = @import("std");
const String = []const u8;

const Error = error{
    OutOfBoundExchange,
    SpinSizeTooLarge,
    UnknownProgram,
    InvalidFormat,
    NotANumber,
    Unsolvable,
    NotEnoughMemory,
};

const SIZE = 16;

const Swap = struct {
    a: u8,
    b: u8,
};

const Instruction = union(enum) {
    Partner: Swap,
    Exchange: Swap,
    Spin: u8,

    fn parse(s: String) Error!Instruction {
        if (s.len == 0) return Error.InvalidFormat;

        if (s[0] == 's') {
            const sizeStr = s[1..];
            return .{ .Spin = std.fmt.parseInt(u8, sizeStr, 10) catch return Error.NotANumber };
        }

        if (s[0] == 'x') {
            const abStr = s[1..];
            var split = std.mem.splitScalar(u8, abStr, '/');
            const aStr = split.next() orelse return Error.InvalidFormat;
            const bStr = split.next() orelse return Error.InvalidFormat;
            return .{ .Exchange = .{
                .a = std.fmt.parseInt(u8, aStr, 10) catch return Error.NotANumber,
                .b = std.fmt.parseInt(u8, bStr, 10) catch return Error.NotANumber,
            } };
        }

        if (s[0] == 'p') {
            const abStr = s[1..];
            if (abStr.len != 3 or abStr[1] != '/') return Error.InvalidFormat;
            return .{ .Partner = .{
                .a = abStr[0],
                .b = abStr[2],
            } };
        }

        return Error.InvalidFormat;
    }
};

fn spin(items: anytype, size: u8) Error!void {
    const arrSize = comptime items.len; // Ensure items are an array or pointer to array type
    if (size > items.len) return Error.SpinSizeTooLarge;
    var aux: [arrSize]u8 = undefined;
    @memcpy(aux[0..size], items[arrSize - size .. arrSize]);
    @memcpy(aux[size..arrSize], items[0 .. arrSize - size]);
    @memcpy(items, &aux);
}

fn exchange(items: []u8, a: u8, b: u8) Error!void {
    if (a >= items.len or b >= items.len) return Error.OutOfBoundExchange;
    const aux = items[a];
    items[a] = items[b];
    items[b] = aux;
}

fn partner(items: []u8, a: u8, b: u8) Error!void {
    const ai = std.mem.findScalar(u8, items, a) orelse return Error.UnknownProgram;
    const bi = std.mem.findScalar(u8, items, b) orelse return Error.UnknownProgram;
    try exchange(items, @intCast(ai), @intCast(bi));
}

fn dance(items: anytype, instruction: Instruction) Error!void {
    switch (instruction) {
        .Exchange => |swap| {
            try exchange(items, swap.a, swap.b);
        },
        .Partner => |swap| {
            try partner(items, swap.a, swap.b);
        },
        .Spin => |s| {
            try spin(items, s);
        },
    }
}

pub fn danceAll(items: *[SIZE]u8, input: String) Error!void {
    var is = std.mem.splitScalar(u8, input, ',');
    while (is.next()) |ins| {
        try dance(items, try Instruction.parse(ins));
    }
}

pub fn solvePartOne(input: String) Error![SIZE]u8 {
    var items: [SIZE]u8 = undefined;
    for (0..SIZE) |i| {
        items[i] = @intCast(i + 'a');
    }

    try danceAll(&items, input);
    return items;
}

pub fn solvePartTwo(input: String, gpa: std.mem.Allocator) Error![SIZE]u8 {
    var items: [SIZE]u8 = undefined;
    for (0..SIZE) |i| {
        items[i] = @intCast(i + 'a');
    }

    var step: usize = 0;
    var mem = std.StringHashMapUnmanaged(usize).empty;
    defer {
        var ks = mem.keyIterator();
        while (ks.next()) |k| {
            gpa.free(k.*);
        }
        mem.deinit(gpa);
    }

    {
        const startState = gpa.alloc(u8, SIZE) catch return Error.NotEnoughMemory;
        @memcpy(startState, &items);
        mem.put(gpa, startState, step) catch return Error.NotEnoughMemory;
    }

    const iterations = 1_000_000_000;
    while (step < iterations) {
        try danceAll(&items, input);
        step += 1;

        if (mem.contains(&items)) {
            const start = mem.get(&items) orelse unreachable;
            const cycleLength = step - start;
            const rem = (iterations - step) % cycleLength;
            for (0..rem) |_| {
                try danceAll(&items, input);
            }
            return items;
        } else {
            const key = gpa.alloc(u8, SIZE) catch return Error.NotEnoughMemory;
            @memcpy(key, &items);
            mem.put(gpa, key, step) catch return Error.NotEnoughMemory;
        }
    }

    return Error.Unsolvable;
}

test "Example Part One" {
    try std.testing.expectEqual(0, try solvePartOne("", std.testing.allocator));
}

test "Spin, exchange, partner" {
    var arr = [_]u8{ 'a', 'b', 'c', 'd', 'e' };
    try spin(&arr, 3);
    try std.testing.expectEqualSlices(u8, &[_]u8{ 'c', 'd', 'e', 'a', 'b' }, &arr);
    try exchange(&arr, 0, 2);
    try std.testing.expectEqualSlices(u8, &[_]u8{ 'e', 'd', 'c', 'a', 'b' }, &arr);
    try partner(&arr, 'a', 'd');
    try std.testing.expectEqualSlices(u8, &[_]u8{ 'e', 'a', 'c', 'd', 'b' }, &arr);
}
