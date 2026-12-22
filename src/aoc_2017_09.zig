const std = @import("std");
const String = []const u8;

const Error = error{
    NoClosingAngle,
    NoClosingBrace,
    UnexpectedCharacter,
};

const Result = struct {
    score: u32,
    garbage: u32,
};

pub fn solve(input: String) Error!Result {
    var score: u32 = 0;
    var garbage: u32 = 0;
    var indent: u32 = 1;
    var index: usize = 0;

    while (index < input.len) : (index += 1) {
        switch (input[index]) {
            '{' => {
                score += indent;
                indent += 1;
            },
            '}' => {
                indent -= 1;
                if (index < input.len - 1 and input[index + 1] == ',') {
                    index += 1;
                }
            },
            '<' => { // skip 'commented garbage'
                index += 1;
                const start = index; // remember when we started skipping
                var escaped: u32 = 0;
                if (index >= input.len) return Error.NoClosingAngle;
                while (input[index] != '>') : (index += 1) {
                    if (index >= input.len) return Error.NoClosingAngle;
                    if (input[index] == '!') {
                        escaped += 2; // the ! and the escaped character
                        index += 1;
                        if (index >= input.len) return Error.NoClosingAngle;
                    }
                }
                garbage += @intCast(index - start - escaped);
                if (index < input.len - 1 and input[index + 1] == ',') {
                    index += 1;
                }
            },
            else => {
                std.debug.print("Unexpected character {c} at index {d}\n", .{ input[index], index });
                std.debug.print("                     {s}\n", .{input[0..index]});
                return Error.UnexpectedCharacter;
            },
        }
    }

    return .{ .score = score, .garbage = garbage };
}
pub fn solvePartOne(input: String) Error!u32 {
    return (try solve(input)).score;
}
pub fn solvePartTwo(input: String) Error!u32 {
    return (try solve(input)).garbage;
}

test "Example Part One" {
    try std.testing.expectEqual(1, try solvePartOne("{}"));
    try std.testing.expectEqual(1, try solvePartOne("{<a>,<a>,<a>,<a>}"));
    try std.testing.expectEqual(6, try solvePartOne("{{{}}}"));
    try std.testing.expectEqual(5, try solvePartOne("{{},{}}"));
}

test "Example Part Two" {
    try std.testing.expectEqual(10, try solvePartTwo("{<{o\"i!a,<{i<a>}"));
}
