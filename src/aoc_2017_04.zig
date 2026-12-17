const std = @import("std");
pub const String = []const u8;

const Error = error{NotEnoughMemory};

pub fn solvePartOne(input: String, memory: []u8) Error!u32 {
    @memset(memory, 0);
    var fba = std.heap.FixedBufferAllocator.init(memory);
    defer fba.reset();
    var lineIterator = std.mem.splitScalar(u8, input, '\n');
    var res: u32 = 0;
    var set: std.StringHashMapUnmanaged(void) = .empty;
    while (lineIterator.next()) |line| {
        var wordIterator = std.mem.splitScalar(u8, line, ' ');
        var valid = true;
        while (wordIterator.next()) |word| {
            if (set.contains(word)) {
                valid = false;
                break;
            } else {
                set.put(fba.allocator(), word, {}) catch return Error.NotEnoughMemory;
            }
        }
        if (valid) res += 1;
        set.clearRetainingCapacity();
    }
    return res;
}

fn anagram(a: String, b: String) bool {
    var presentInA: [26]usize = undefined;
    if (a.len != b.len) return false;
    @memset(&presentInA, 0);
    for (a) |ca| {
        std.debug.assert(ca >= 'a' and ca <= 'z');
        presentInA[@intCast(ca - 'a')] += 1;
    }
    for (b) |cb| {
        std.debug.assert(cb >= 'a' and cb <= 'z');
        if (presentInA[@intCast(cb - 'a')] == 0) return false;
        presentInA[@intCast(cb - 'a')] -= 1;
    }
    return true;
}

pub fn solvePartTwo(input: String, memory: []u8) Error!u32 {
    @memset(memory, 0);
    var fba = std.heap.FixedBufferAllocator.init(memory);
    defer fba.reset();
    var lineIterator = std.mem.splitScalar(u8, input, '\n');
    var res: u32 = 0;
    var set: std.StringHashMapUnmanaged(void) = .empty;
    while (lineIterator.next()) |line| {
        var wordIterator = std.mem.splitScalar(u8, line, ' ');
        var valid = true;
        while (wordIterator.next()) |word| {
            if (set.contains(word)) {
                valid = false;
                break;
            } else {
                set.put(fba.allocator(), word, {}) catch return Error.NotEnoughMemory;
            }
        }
        if (!valid) continue;
        var as = set.keyIterator();
        while (as.next()) |a| {
            var bs = set.keyIterator();
            while (bs.next()) |b| {
                if (std.mem.eql(u8, a.*, b.*)) continue;
                if (anagram(a.*, b.*)) {
                    valid = false;
                    break;
                }
            }
            if (!valid) break;
        }
        if (valid) res += 1;
        set.clearRetainingCapacity();
    }
    return res;
}

test "Example part One" {
    var memory: [1000]u8 = undefined;
    try std.testing.expectEqual(2, try solvePartOne(@embedFile("tests/04_one.txt"), &memory));
}

test "Example part Two" {
    var memory: [1000]u8 = undefined;
    try std.testing.expect(anagram("oiii", "ioii"));
    try std.testing.expect(!anagram("abcde", "fghij"));
    try std.testing.expectEqual(3, try solvePartTwo(@embedFile("tests/04_two.txt"), &memory));
}
