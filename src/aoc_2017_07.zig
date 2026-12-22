const std = @import("std");
const String = []const u8;

const Error = error{
    NotEnoughMemory,
    InvalidFormat,
    NoRootNode,
    Unsolvable,
};

const Tree = struct {
    links: std.StringHashMapUnmanaged([]const String) = .empty,
    weights: std.StringHashMapUnmanaged(u32) = .empty,
    sums: std.StringHashMapUnmanaged(u32) = .empty,

    fn deinit(self: *Tree, gpa: std.mem.Allocator) void {
        self.links.deinit(gpa);
        self.weights.deinit(gpa);
        self.sums.deinit(gpa);
    }

    fn parse(gpa: std.mem.Allocator, input: String) Error!Tree {
        var tree: Tree = .{};
        var lines = std.mem.splitScalar(u8, input, '\n');
        while (lines.next()) |line| {
            if (std.mem.cut(u8, line, " -> ")) |linking| {
                const parentAndWeight = std.mem.cut(u8, linking.@"0", " ") orelse return Error.InvalidFormat;
                const parent = parentAndWeight.@"0";
                const w = std.fmt.parseInt(u32, parentAndWeight.@"1"[1 .. parentAndWeight.@"1".len - 1], 10) catch return Error.InvalidFormat;
                var children = std.ArrayList(String).empty;
                var childrenIterator = std.mem.splitSequence(u8, linking.@"1", ", ");
                while (childrenIterator.next()) |child| {
                    children.append(gpa, child) catch return Error.NotEnoughMemory;
                }
                try tree.putWeight(gpa, parent, w);
                try tree.putLinks(gpa, parent, children.items);
            } else {
                const parentAndWeight = std.mem.cut(u8, line, " ") orelse return Error.InvalidFormat;
                const parent = parentAndWeight.@"0";
                const w = std.fmt.parseInt(u32, parentAndWeight.@"1"[1 .. parentAndWeight.@"1".len - 1], 10) catch return Error.InvalidFormat;
                try tree.putWeight(gpa, parent, w);
            }
        }
        return tree;
    }

    fn putLinks(self: *Tree, gpa: std.mem.Allocator, parent: String, children: []const String) Error!void {
        self.links.put(gpa, parent, children) catch return Error.NotEnoughMemory;
    }

    fn putWeight(self: *Tree, gpa: std.mem.Allocator, parent: String, w: u32) Error!void {
        self.weights.put(gpa, parent, w) catch return Error.NotEnoughMemory;
    }

    fn root(self: Tree) Error!String {
        var nodes = self.weights.keyIterator();
        var res: ?String = null;
        while (nodes.next()) |node| nodeLoop: {
            var parents = self.links.iterator();
            var parentFound = false;
            while (parents.next()) |parent| parentLoop: {
                for (parent.value_ptr.*) |child| {
                    if (std.mem.eql(u8, node.*, child)) {
                        parentFound = true;
                        break :parentLoop;
                    }
                }
            }
            if (!parentFound) {
                res = node.*;
                break :nodeLoop;
            }
        }

        return res orelse return Error.NoRootNode;
    }

    fn computeSums(self: *Tree, gpa: std.mem.Allocator) Error!void {
        if (self.sums.size != 0)
            // Already computed
            return;
        _ = try self._computeSum(gpa, try self.root());
    }

    fn _computeSum(self: *Tree, gpa: std.mem.Allocator, node: String) Error!u32 {
        if (self.sums.contains(node)) return self.sums.get(node) orelse unreachable;
        std.debug.assert(self.weights.contains(node));
        var res: u32 = self.weights.get(node) orelse unreachable;
        if (self.links.get(node)) |children| {
            for (children) |child| {
                res += try self._computeSum(gpa, child);
            }
        }
        self.sums.put(gpa, node, res) catch return Error.NotEnoughMemory;
        return res;
    }

    fn sum(self: Tree, node: String) u32 {
        std.debug.assert(self.sums.contains(node));
        return self.sums.get(node) orelse unreachable;
    }

    fn weight(self: Tree, node: String) u32 {
        std.debug.assert(self.weights.contains(node));
        return self.weights.get(node) orelse unreachable;
    }

    fn sameValue(self: Tree, children: []const String) bool {
        if (children.len == 0) return true;
        const value = self.sum(children[0]);
        for (children) |child| {
            if (self.sum(child) != value) return false;
        }
        return true;
    }

    fn findMostFrequentValue(self: Tree, children: []const String) Error!u32 {
        std.debug.assert(children.len > 0);
        var a: ?u32 = null;
        var b: ?u32 = null;
        if (children.len == 1) return self.sum(children[0]);
        for (children) |child| {
            if (a == null) {
                a = self.sum(child);
            } else if (b == null) {
                b = self.sum(child);
                if (a.? == b.?) return a.?;
            } else {
                const c = self.sum(child);
                if (c == a.?) return c;
                return b.?;
            }
        }
        return Error.Unsolvable; // undecidable, only two different values
    }

    /// Weird algorithm TBH
    /// Returns the adapted weight of the node that should be modified
    fn balance(self: *Tree, node: String, value: u32) Error!u32 {
        std.debug.assert(self.sums.contains(node));
        std.debug.assert(self.weights.contains(node));
        const s = self.sum(node);
        const w = self.weight(node);
        if (s != value) { // We detected a mismatched node, solve it
            if (self.links.get(node)) |children| {
                if (self.sameValue(children)) {
                    // All children are balanced, this node's weight must be adapted
                    if (value >= s) {
                        return w + (value - s);
                    } else {
                        return w - (s - value);
                    }
                    return w + (value - s);
                } else {
                    const target = (value - w);
                    std.debug.assert(target % children.len == 0);
                    const each: u32 = @intCast(target / children.len);
                    for (children) |child| {
                        if (self.sum(child) != each) {
                            return try self.balance(child, each);
                        }
                    }
                    unreachable; // sameValue(...) returned false so at least one child must have been triggered in the above loop
                }
            } else {
                return value; // This is a leaf node, it's weight must be adapted
            }
        } else {
            if (self.links.get(node)) |children| {
                const each = try self.findMostFrequentValue(children);
                for (children) |child| {
                    if (self.sum(child) != each) {
                        return try self.balance(child, each);
                    }
                }
                return Error.Unsolvable; // At least one child must be unbalanced
            }
        }
        return Error.Unsolvable;
    }
};

pub fn solvePartOne(input: String, memory: []u8) Error!String {
    var fba = std.heap.FixedBufferAllocator.init(memory);
    defer fba.reset();
    var tree: Tree = try .parse(fba.allocator(), input);
    defer tree.deinit(fba.allocator());
    return try tree.root();
}

const IntPair = struct {
    a: u32,
    b: u32,
};

pub fn solvePartTwo(input: String, memory: []u8) Error!u32 {
    var fba = std.heap.FixedBufferAllocator.init(memory);
    defer fba.reset();
    var tree: Tree = try .parse(fba.allocator(), input);
    defer tree.deinit(fba.allocator());
    try tree.computeSums(fba.allocator());
    const root = try tree.root();
    return try tree.balance(root, tree.sum(root));
}

test "Example Part One" {
    var memory: [4086]u8 = undefined;
    try std.testing.expectEqualStrings("tknk", try solvePartOne(@embedFile("tests/07.txt"), &memory));
}

test "Example Part Two" {
    var memory: [4086]u8 = undefined;
    try std.testing.expectEqual(60, try solvePartTwo(@embedFile("tests/07.txt"), &memory));
}
