const std = @import("std");
const String = []const u8;

const Error = error{
    NotANumber,
};

pub fn solvePartOne(input: String) Error!u32 {
    var lineIterator = std.mem.splitScalar(u8, input, '\n');
    var res: u32 = 0;
    while (lineIterator.next()) |line| {
        var max: u32 = std.math.minInt(u32);
        var min: u32 = std.math.maxInt(u32);
        var numberIterator = std.mem.splitScalar(u8, line, '\t');
        while (numberIterator.next()) |number| {
            const n = std.fmt.parseInt(u32, number, 10) catch {
                return Error.NotANumber;
            };
            min = @min(min, n);
            max = @max(max, n);
        }
        res += max - min;
    }
    return res;
}
pub fn solvePartTwo(input: String) Error!u32 {
    var lineIterator = std.mem.splitScalar(u8, input, '\n');
    var res: u32 = 0;
    while (lineIterator.next()) |line| {
        var iteratorA = std.mem.splitScalar(u8, line, '\t');
        var indexA: usize = 0;
        while (iteratorA.next()) |numberA| : (indexA += 1) outerLoop: {
            const a = std.fmt.parseInt(u32, numberA, 10) catch {
                return Error.NotANumber;
            };

            var iteratorB = std.mem.splitScalar(u8, line, '\t');
            var indexB: usize = 0;
            while (iteratorB.next()) |numberB| : (indexB += 1) {
                if (indexB <= indexA) continue; // check each pair only once, do not check a number against itself
                const b = std.fmt.parseInt(u32, numberB, 10) catch {
                    return Error.NotANumber;
                };
                if (a % b == 0 or b % a == 0) {
                    res += @max(a, b) / @min(a, b);
                    break :outerLoop;
                }
            }
        }
    }
    return res;
}
