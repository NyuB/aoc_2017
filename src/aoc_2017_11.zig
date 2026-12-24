const std = @import("std");
const String = []const u8;

const Error = error{
    NotEnoughMemory,
    InvalidFormat,
    TooFar,
};

/// https://codeforces.com/blog/entry/154581
const Hex = struct {
    const zero = Hex{ .q = 0, .r = 0, .s = 0 };

    q: i32,
    r: i32,
    s: i32,

    fn north(self: Hex) Hex {
        var res = self;
        res.q -= 1;
        res.s += 1;
        return res;
    }

    fn south(self: Hex) Hex {
        var res = self;
        res.q += 1;
        res.s -= 1;
        return res;
    }

    fn northWest(self: Hex) Hex {
        var res = self;
        res.r += 1;
        res.q -= 1;
        return res;
    }

    fn northEast(self: Hex) Hex {
        var res = self;
        res.r -= 1;
        res.s += 1;
        return res;
    }

    fn southWest(self: Hex) Hex {
        var res = self;
        res.r += 1;
        res.s -= 1;
        return res;
    }

    fn southEast(self: Hex) Hex {
        var res = self;
        res.q += 1;
        res.r -= 1;
        return res;
    }

    fn eql(a: Hex, b: Hex) bool {
        return a.q == b.q and a.r == b.r and a.s == b.s;
    }

    fn manhattanDistance(a: Hex, b: Hex) u32 {
        const dq = @abs(b.q - a.q);
        const dr = @abs(b.r - a.r);
        const ds = @abs(b.s - a.s);
        const d = (dq + dr + ds);
        std.debug.assert(d % 2 == 0);
        return d / 2;
    }
};

const Instruction = enum {
    N,
    NE,
    NW,
    S,
    SE,
    SW,

    fn parse(s: String) Error!Instruction {
        // North
        if (std.mem.eql(u8, s, "n")) {
            return .N;
        }
        if (std.mem.eql(u8, s, "ne")) {
            return .NE;
        }
        if (std.mem.eql(u8, s, "nw")) {
            return .NW;
        }

        // South
        if (std.mem.eql(u8, s, "s")) {
            return .S;
        }
        if (std.mem.eql(u8, s, "se")) {
            return .SE;
        }
        if (std.mem.eql(u8, s, "sw")) {
            return .SW;
        }

        return Error.InvalidFormat;
    }
};

fn move(hex: Hex, instruction: Instruction) Hex {
    return switch (instruction) {
        .N => hex.north(),
        .NE => hex.northEast(),
        .NW => hex.northWest(),
        .S => hex.south(),
        .SE => hex.southEast(),
        .SW => hex.southWest(),
    };
}

pub fn solvePartOne(input: String) Error!u32 {
    var target: Hex = .zero;
    var instructions = std.mem.splitScalar(u8, input, ',');
    while (instructions.next()) |is| {
        target = move(target, try Instruction.parse(is));
    }
    return target.manhattanDistance(.zero);
}

pub fn solvePartTwo(input: String) Error!u32 {
    var target: Hex = .zero;
    var instructions = std.mem.splitScalar(u8, input, ',');
    var max: u32 = 0;
    while (instructions.next()) |is| {
        target = move(target, try Instruction.parse(is));
        max = @max(max, target.manhattanDistance(.zero));
    }
    return max;
}

test "Example Part One" {
    try std.testing.expectEqual(3, try solvePartOne("ne,ne,ne"));
    try std.testing.expectEqual(0, try solvePartOne("ne,ne,sw,sw"));
    try std.testing.expectEqual(2, try solvePartOne("ne,ne,s,s"));
    try std.testing.expectEqual(3, try solvePartOne("se,sw,se,sw,sw"));
}
