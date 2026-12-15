const std = @import("std");
pub const String = []const u8;

const Error = error{
    NotADigit,
    NotEvenLength,
};

fn digit(c: u8) Error!u8 {
    if (std.ascii.isDigit(c)) {
        return c - '0';
    } else return Error.NotADigit;
}

pub fn solvePartOne(input: String) Error!i32 {
    var res: i32 = 0;
    for (0..input.len) |i| {
        const bi = (i + 1) % input.len;
        const a = try digit(input[i]);
        const b = try digit(input[bi]);
        if (a == b) {
            res += a;
        }
    }
    return res;
}

pub fn solvePartTwo(input: String) Error!i32 {
    if (input.len % 2 != 0) return Error.NotEvenLength;
    var res: i32 = 0;
    const span = input.len / 2;
    for (0..input.len) |i| {
        const bi = (i + span) % input.len;
        const a = try digit(input[i]);
        const b = try digit(input[bi]);
        if (a == b) {
            res += a;
        }
    }
    return res;
}

test "Example Part One" {
    try std.testing.expectEqual(3, try solvePartOne("1122"));
    try std.testing.expectEqual(4, try solvePartOne("1111"));
    try std.testing.expectEqual(0, try solvePartOne("1234"));
    try std.testing.expectEqual(9, try solvePartOne("91212129"));
}
