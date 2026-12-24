const std = @import("std");
const builtin = @import("builtin");
const Io = std.Io;

const Error = error{
    MissingArgument,
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.arena.allocator();
    var args = if (builtin.os.tag == .windows) try init.minimal.args.iterateAllocator(gpa) else init.minimal.args.iterate();
    defer {
        if (builtin.os.tag == .windows) args.deinit();
    }
    _ = args.next() orelse return Error.MissingArgument; // skip program name
    const year = args.next() orelse return Error.MissingArgument;
    const day = args.next() orelse return Error.MissingArgument;
    var fileWriter_buffer: [512]u8 = undefined;
    {
        const solverFileName = args.next() orelse try std.fmt.allocPrint(gpa, "src/aoc_{s}_{s}.zig", .{ year, day });
        var file = try std.Io.Dir.cwd().createFile(io, solverFileName, .{});
        defer file.close(io);
        var fileWriter = file.writer(io, &fileWriter_buffer);
        try fileWriter.interface.writeAll(
            \\const std = @import("std");
            \\const String = []const u8;
            \\
            \\const Error = error {};
            \\
            \\pub fn solvePartOne(input: String, gpa: std.mem.Allocator) Error!u32 {
            \\    _ = input;
            \\    _ = gpa;
            \\    return 0;
            \\}
            \\
            \\pub fn solvePartTwo(input: String, gpa: std.mem.Allocator) Error!u32 {
            \\    _ = input;
            \\    _ = gpa;
            \\    return 0;
            \\}
            \\
            \\test "Example Part One" {
            \\    try std.testing.expectEqual(0, try solvePartOne("", std.testing.allocator));
            \\}
            \\
        );
        try fileWriter.flush();
    }

    {
        const inputFileName = args.next() orelse try std.fmt.allocPrint(gpa, "inputs/{s}/{s}.txt", .{ year, day });
        var file = try std.Io.Dir.cwd().createFile(io, inputFileName, .{});
        defer file.close(io);
        var fileWriter = file.writer(io, &fileWriter_buffer);
        try fileWriter.interface.print("TODO: replace with actual problem input for {s}-{s}\n", .{ year, day });
        try fileWriter.flush();
    }

    {
        const rootFileName = args.next() orelse try std.fmt.allocPrint(gpa, "src/root.zig", .{});
        var file = try std.Io.Dir.cwd().openFile(io, rootFileName, .{ .mode = .read_write });
        defer file.close(io);
        var fileReader_buffer: [512]u8 = undefined;
        var fileWriter = file.writer(io, &fileWriter_buffer);
        var fileReader = file.reader(io, &fileReader_buffer);
        var foundAocLines = false;
        var wroteAocLine = false;
        var alreadyThere = false;
        const aocLine = try std.fmt.allocPrint(gpa, "pub const aoc_{s}_{s} = @import(\"aoc_{s}_{s}.zig\");\n", .{ year, day, year, day });
        defer gpa.free(aocLine);

        var bytesToWrite = std.ArrayList(u8).empty;
        defer bytesToWrite.deinit(gpa);

        while (fileReader.interface.takeDelimiterInclusive('\n') catch null) |line| {
            if (std.mem.startsWith(u8, line, "pub const aoc_")) {
                if (std.mem.eql(u8, aocLine, line)) {
                    alreadyThere = true;
                }
                foundAocLines = true;
            } else if (foundAocLines and !wroteAocLine and !alreadyThere) {
                try bytesToWrite.appendSlice(gpa, aocLine);
                wroteAocLine = true;
            }
            try bytesToWrite.appendSlice(gpa, line);
        }

        try fileWriter.interface.writeAll(bytesToWrite.items);
        try fileWriter.flush();
    }
}
