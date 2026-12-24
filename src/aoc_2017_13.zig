const std = @import("std");
const String = []const u8;

const Error = error{
    InvalidFormat,
    NotANumber,
    NotEnoughMemory,
    NoSolutionFound, // Could not find a delay within the limit
};

const Layer = struct {
    index: usize,
    span: usize,

    fn parse(line: String) Error!Layer {
        var split = std.mem.splitSequence(u8, line, ": ");
        const index = split.next() orelse return Error.InvalidFormat;
        const span = split.next() orelse return Error.InvalidFormat;
        return .{
            .index = std.fmt.parseInt(usize, index, 10) catch return Error.NotANumber,
            .span = std.fmt.parseInt(usize, span, 10) catch return Error.NotANumber,
        };
    }
};

const State = struct {
    forward: bool,
    position: usize,

    const init = State{ .forward = true, .position = 0 };
    fn tick(self: *State, layer: Layer) void {
        if (self.forward) {
            self.position += 1;
            if (self.position == layer.span) {
                self.position -= 2;
                self.forward = false;
            }
        } else {
            if (self.position == 0) {
                self.position += 1;
                self.forward = true;
            } else {
                self.position -= 1;
            }
        }
    }
};

fn tick(state: []State, layers: []Layer) void {
    std.debug.assert(state.len == layers.len);
    for (layers, 0..) |l, i| {
        state[i].tick(l);
    }
}

pub fn solvePartOne(input: String, gpa: std.mem.Allocator) Error!u32 {
    var layers = std.ArrayList(Layer).empty;
    defer layers.deinit(gpa);

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        layers.append(gpa, try Layer.parse(line)) catch return Error.NotEnoughMemory;
    }

    const state = gpa.alloc(State, layers.items.len) catch return Error.NotEnoughMemory;
    defer gpa.free(state);
    @memset(state, .init);
    var position: usize = 0;
    var score: u32 = 0;
    for (layers.items, 0..) |l, li| {
        for (position..(l.index)) |_| {
            tick(state, layers.items);
        }
        position = l.index;
        if (state[li].position == 0) { // Caught !
            score += @intCast(l.index * l.span);
        }
    }
    return score;
}

pub fn solvePartTwo(input: String, gpa: std.mem.Allocator) Error!u32 {
    var layers = std.ArrayList(Layer).empty;
    defer layers.deinit(gpa);

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        layers.append(gpa, try Layer.parse(line)) catch return Error.NotEnoughMemory;
    }

    const state = gpa.alloc(State, layers.items.len) catch return Error.NotEnoughMemory;
    const initState = gpa.alloc(State, layers.items.len) catch return Error.NotEnoughMemory;
    defer gpa.free(state);
    defer gpa.free(initState);
    @memset(initState, .init);

    var delay: u32 = 0;
    while (delay <= 10_000_000) : (delay += 1) {
        var position: usize = 0;
        var caught = false;
        @memcpy(state, initState);
        for (layers.items, 0..) |l, li| innerLoop: {
            for (position..(l.index)) |_| {
                tick(state, layers.items);
            }
            position = l.index;
            if (state[li].position == 0) {
                caught = true;
                break :innerLoop;
            }
        }
        if (!caught) {
            return delay;
        }
        tick(initState, layers.items);
    }

    return Error.NoSolutionFound;
}

test "Example Part One" {
    try std.testing.expectEqual(24, try solvePartOne(@embedFile("tests/13.txt"), std.testing.allocator));
}

test "Example Part Two" {
    try std.testing.expectEqual(10, try solvePartTwo(@embedFile("tests/13.txt"), std.testing.allocator));
}
