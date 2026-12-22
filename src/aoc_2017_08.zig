const std = @import("std");
const String = []const u8;

const Error = error{
    InvalidFormat,
    NotANumber,
    NotEnoughMemory,
};

const Action = enum {
    Inc,
    Dec,

    fn parse(s: String) Error!Action {
        if (std.mem.eql(u8, s, "inc")) {
            return .Inc;
        } else if (std.mem.eql(u8, s, "dec")) {
            return .Dec;
        } else return Error.InvalidFormat;
    }
};

const Condition = enum {
    Gt,
    Ge,
    Lt,
    Le,
    Eq,
    Ne,

    fn parse(s: String) Error!Condition {
        if (std.mem.eql(u8, s, ">")) {
            return .Gt;
        } else if (std.mem.eql(u8, s, ">=")) {
            return .Ge;
        } else if (std.mem.eql(u8, s, "<")) {
            return .Lt;
        } else if (std.mem.eql(u8, s, "<=")) {
            return .Le;
        } else if (std.mem.eql(u8, s, "==")) {
            return .Eq;
        } else if (std.mem.eql(u8, s, "!=")) {
            return .Ne;
        } else return Error.InvalidFormat;
    }
};

const Instruction = struct {
    /// Target register of the action
    register: String,
    action: Action,
    /// Amount for the action
    amount: i32,
    condition: Condition,
    /// Left operand of the condition
    left: String,
    /// Right operand of the condition
    right: i32,

    fn parse(line: String) Error!Instruction {
        var it = std.mem.splitScalar(u8, line, ' ');
        const register = it.next() orelse return Error.InvalidFormat;
        const action = try Action.parse(it.next() orelse return Error.InvalidFormat);
        const amount = std.fmt.parseInt(i32, it.next() orelse return Error.InvalidFormat, 10) catch return Error.NotANumber;
        std.debug.assert(std.mem.eql(u8, "if", it.next() orelse return Error.InvalidFormat));
        const left = it.next() orelse return Error.InvalidFormat;
        const condition = try Condition.parse(it.next() orelse return Error.InvalidFormat);
        const right = std.fmt.parseInt(i32, it.next() orelse return Error.InvalidFormat, 10) catch return Error.NotANumber;

        return .{
            .register = register,
            .action = action,
            .amount = amount,
            .condition = condition,
            .left = left,
            .right = right,
        };
    }
};

const Result = struct {
    bestFinal: i32,
    bestAllTime: i32,

    fn init() Result {
        return .{
            .bestFinal = std.math.minInt(i32),
            .bestAllTime = std.math.minInt(i32),
        };
    }
};

pub fn solve(input: String, gpa: std.mem.Allocator) Error!Result {
    // Reserve first
    var instructions = std.ArrayList(Instruction).empty;
    defer instructions.deinit(gpa);
    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |line| {
        instructions.append(gpa, try Instruction.parse(line)) catch return Error.NotEnoughMemory;
    }
    var registers = std.StringHashMapUnmanaged(i32).empty;
    defer registers.deinit(gpa);
    for (instructions.items) |instruction| {
        registers.put(gpa, instruction.register, 0) catch return Error.NotEnoughMemory;
        registers.put(gpa, instruction.left, 0) catch return Error.NotEnoughMemory;
    }

    errdefer unreachable; // No failure zone
    var result = Result.init();
    for (instructions.items) |instruction| {
        const cond = switch (instruction.condition) {
            .Gt => registers.get(instruction.left).? > instruction.right,
            .Ge => registers.get(instruction.left).? >= instruction.right,
            .Lt => registers.get(instruction.left).? < instruction.right,
            .Le => registers.get(instruction.left).? <= instruction.right,
            .Eq => registers.get(instruction.left).? == instruction.right,
            .Ne => registers.get(instruction.left).? != instruction.right,
        };
        if (!cond) continue;
        const at = registers.getEntry(instruction.register).?;
        switch (instruction.action) {
            .Inc => at.value_ptr.* = at.value_ptr.* + instruction.amount,
            .Dec => at.value_ptr.* = at.value_ptr.* - instruction.amount,
        }
        result.bestAllTime = @max(result.bestAllTime, at.value_ptr.*);
    }

    var regs = registers.valueIterator();
    while (regs.next()) |r| {
        result.bestFinal = @max(r.*, result.bestFinal);
    }
    return result;
}

pub fn solvePartOne(input: String, gpa: std.mem.Allocator) Error!i32 {
    const result = try solve(input, gpa);
    return result.bestFinal;
}

pub fn solvePartTwo(input: String, gpa: std.mem.Allocator) Error!i32 {
    const result = try solve(input, gpa);
    return result.bestAllTime;
}

test "Example Part One" {
    try std.testing.expectEqual(1, try solvePartOne(@embedFile("tests/08.txt"), std.testing.allocator));
}

test "Example Part Two" {
    try std.testing.expectEqual(10, try solvePartTwo(@embedFile("tests/08.txt"), std.testing.allocator));
}
