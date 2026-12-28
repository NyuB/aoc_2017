const std = @import("std");
const String = []const u8;
const BigNumber = u64;

const Error = error{
    NotANumber,
    InvalidFormat,
    MissingLineA,
    MissingLineB,
    TooManyLines,
};

const Generator = struct {
    seed: BigNumber,
    factor: BigNumber,
    divisor: BigNumber,
    filter: BigNumber,

    fn next(self: *Generator) BigNumber {
        var res = self.seed * self.factor;
        res = res % self.divisor;
        self.seed = res;
        return res;
    }

    fn nextFiltered(self: *Generator) BigNumber {
        var res = self.seed * self.factor;
        res = res % self.divisor;
        while (res % self.filter != 0) {
            res = res * self.factor;
            res = res % self.divisor;
        }
        self.seed = res;
        return res;
    }

    fn A(seed: BigNumber) Generator {
        return .{
            .seed = seed,
            .divisor = 2147483647,
            .factor = 16807,
            .filter = 4,
        };
    }

    fn B(seed: BigNumber) Generator {
        return .{
            .seed = seed,
            .divisor = 2147483647,
            .factor = 48271,
            .filter = 8,
        };
    }
};

fn parseSeed(line: String, tag: String) Error!BigNumber {
    if (std.mem.find(u8, line, tag) == null) return Error.InvalidFormat;
    var split = std.mem.splitSequence(u8, line, "starts with ");
    _ = split.next();
    const nb = split.next() orelse return Error.InvalidFormat;
    return std.fmt.parseInt(BigNumber, nb, 10) catch return Error.NotANumber;
}

pub fn solvePartOne(input: String) Error!u32 {
    var lines = std.mem.splitScalar(u8, input, '\n');
    const lineA = lines.next() orelse return Error.MissingLineA;
    const lineB = lines.next() orelse return Error.MissingLineB;
    if (lines.next() != null) return Error.TooManyLines;

    const seedA = try parseSeed(lineA, "Generator A starts with");
    const seedB = try parseSeed(lineB, "Generator B starts with");
    var genA = Generator.A(seedA);
    var genB = Generator.B(seedB);

    const iterations = 40_000_000;
    var res: u32 = 0;
    const lowest16Bits = 0xFFFF;
    for (0..iterations) |_| {
        const a = genA.next();
        const b = genB.next();
        if ((a & lowest16Bits) == (b & lowest16Bits)) res += 1;
    }

    return res;
}

pub fn solvePartTwo(input: String) Error!u32 {
    var lines = std.mem.splitScalar(u8, input, '\n');
    const lineA = lines.next() orelse return Error.MissingLineA;
    const lineB = lines.next() orelse return Error.MissingLineB;
    if (lines.next() != null) return Error.TooManyLines;

    const seedA = try parseSeed(lineA, "Generator A starts with");
    const seedB = try parseSeed(lineB, "Generator B starts with");
    var genA = Generator.A(seedA);
    var genB = Generator.B(seedB);

    const iterations = 5_000_000;
    var res: u32 = 0;
    const lowest16Bits = 0xFFFF;
    for (0..iterations) |_| {
        const a = genA.nextFiltered();
        const b = genB.nextFiltered();
        if ((a & lowest16Bits) == (b & lowest16Bits)) res += 1;
    }

    return res;
}

test "Example Part One" {
    try std.testing.expectEqual(588, try solvePartOne(
        \\Generator A starts with 65
        \\Generator B starts with 8921
    ));
}

test "Example Part Two" {
    try std.testing.expectEqual(309, try solvePartTwo(
        \\Generator A starts with 65
        \\Generator B starts with 8921
    ));
}
