const std = @import("std");
const String = []const u8;

const Error = error{
    // we require that the input is in ascending order without hole
    InputNotSorted,
    NotEnoughMemory,
    InvalidFormat,
};

const Graph = struct {
    nodes: [][]usize, // map id -> linked nodes' ids
    fn groupSize(self: Graph, gpa: std.mem.Allocator, start: usize) Error!usize {
        const track = gpa.alloc(bool, self.nodes.len) catch return Error.NotEnoughMemory;
        defer gpa.free(track);
        @memset(track, false);
        return self._groupSize(track, start);
    }

    fn _groupSize(self: Graph, track: []bool, start: usize) usize {
        std.debug.assert(start < self.nodes.len);
        if (track[start]) return 0;
        var res: usize = 1;
        track[start] = true;
        for (self.nodes[start]) |linked| {
            res += self._groupSize(track, linked);
        }
        return res;
    }
    fn groupCount(self: Graph, gpa: std.mem.Allocator) Error!usize {
        const track = gpa.alloc(bool, self.nodes.len) catch return Error.NotEnoughMemory;
        defer gpa.free(track);
        @memset(track, false);
        var res: usize = 0;
        for (0..self.nodes.len) |n| {
            const groupSizeOfN = self._groupSize(track, n);
            if (groupSizeOfN > 0) { // not already counted
                res += 1;
            }
        }
        return res;
    }

    /// Assumes all of this graph has been allocated with the given `gpa`, e.g. by `parse`.
    /// Deallocate manually if you need a finer-grained strategy
    fn deinit(self: *Graph, gpa: std.mem.Allocator) void {
        for (self.nodes) |slice| {
            gpa.free(slice);
        }
        gpa.free(self.nodes);
    }

    /// Expects an input formatted with ascending, consecutive, ids
    fn parse(input: String, gpa: std.mem.Allocator) Error!Graph {
        var nodes = gpa.alloc([]usize, try inputSize(input)) catch return Error.NotEnoughMemory;

        var lines = std.mem.splitScalar(u8, input, '\n');
        var index: usize = 0;
        while (lines.next()) |line| : (index += 1) {
            nodes[index] = gpa.alloc(usize, try linkSize(line)) catch return Error.NotEnoughMemory;
            var it = try linkIterator(line);
            var li: usize = 0;
            while (it.next()) |l| : (li += 1) {
                nodes[index][li] = std.fmt.parseInt(usize, l, 10) catch return Error.InvalidFormat;
            }
            std.debug.assert(nodes[index].len == li);
        }
        std.debug.assert(nodes.len == index);

        return Graph{ .nodes = nodes };
    }

    fn inputSize(input: String) Error!usize {
        var lines = std.mem.splitScalar(u8, input, '\n');
        var res: usize = 0;
        while (lines.next()) |line| {
            var it = std.mem.splitSequence(u8, line, " <-> ");
            const id = it.next() orelse return Error.InvalidFormat;
            const idInt = std.fmt.parseInt(usize, id, 10) catch return Error.InvalidFormat;
            if (idInt != res) return Error.InputNotSorted; // Expect ascending, consecutive ids
            res += 1;
        }
        return res;
    }

    fn linkSize(line: String) Error!usize {
        var it = std.mem.splitSequence(u8, line, " <-> ");
        _ = it.next();
        const links = it.next() orelse return Error.InvalidFormat;
        var res: usize = 0;
        var linkIt = std.mem.splitSequence(u8, links, ", ");
        while (linkIt.next()) |_| {
            res += 1;
        }
        return res;
    }

    fn linkIterator(line: String) Error!std.mem.SplitIterator(u8, .sequence) {
        var it = std.mem.splitSequence(u8, line, " <-> ");
        _ = it.next();
        const links = it.next() orelse return Error.InvalidFormat;
        return std.mem.splitSequence(u8, links, ", ");
    }
};

pub fn solvePartOne(input: String, gpa: std.mem.Allocator) Error!usize {
    var graph = try Graph.parse(input, gpa);
    defer graph.deinit(gpa);
    return graph.groupSize(gpa, 0);
}

pub fn solvePartTwo(input: String, gpa: std.mem.Allocator) Error!usize {
    var graph = try Graph.parse(input, gpa);
    defer graph.deinit(gpa);
    return graph.groupCount(gpa);
}

test "Example Part One" {
    try std.testing.expectEqual(6, try solvePartOne(@embedFile("tests/12.txt"), std.testing.allocator));
}

test "Example Part Two" {
    try std.testing.expectEqual(2, try solvePartTwo(@embedFile("tests/12.txt"), std.testing.allocator));
}
