const std = @import("std");
const String = []const u8;

const Error = error{
    NotANumber,
};
pub fn solvePartOne(input: String) Error!u32 {
    const target = std.fmt.parseInt(u32, input, 10) catch return Error.NotANumber;

    var n: u32 = 1;
    var side: u32 = 1;
    var nextSideN: u32 = 1;
    var i: i32 = 0;
    var j: i32 = 0;
    while (n != target) {
        const distanceToNextSideN = nextSideN - n;
        if (distanceToNextSideN == 0) {
            side += 2;
            nextSideN = n + (side * 4 - 4);
            j += 1;
        } else if (distanceToNextSideN <= (side - 1)) {
            // last side, move right
            j += 1;
        } else if (distanceToNextSideN <= 2 * (side - 1)) {
            i += 1;
        } else if (distanceToNextSideN <= 3 * (side - 1)) {
            j -= 1;
        } else {
            i -= 1;
        }
        n += 1;
    }
    return @abs(i) + @abs(j);
}

pub fn solvePartTwo(input: String) Error!u32 {
    _ = input;
    return 0;
}

test "Example part One" {
    try std.testing.expectEqual(3, try solvePartOne("12"));
    try std.testing.expectEqual(2, try solvePartOne("23"));
    try std.testing.expectEqual(31, try solvePartOne("1024"));
}
