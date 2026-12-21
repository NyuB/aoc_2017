const std = @import("std");
const builtin = @import("builtin");
const Io = std.Io;

const Error = error{
    MissingArgument,
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var args = if (builtin.os.tag == .windows) try init.minimal.args.iterateAllocator(init.arena.allocator()) else init.minimal.args.iterate();
    defer {
        if (builtin.os.tag == .windows) args.deinit();
    }
    _ = args.next() orelse return Error.MissingArgument; // skip program name
    const year = args.next() orelse return Error.MissingArgument;
    const day = args.next() orelse return Error.MissingArgument;
    var fileWriter_buffer: [512]u8 = undefined;
    {
        const solverFileName = args.next() orelse try std.fmt.allocPrint(init.arena.allocator(), "src/aoc_{s}_{s}.zig", .{ year, day });
        var file = try std.Io.Dir.cwd().createFile(io, solverFileName, .{});
        defer file.close(io);
        var fileWriter = file.writer(io, &fileWriter_buffer);
        try fileWriter.interface.writeAll(
            \\const std = @import("std");
            \\const String = []const u8;
            \\
            \\const Error = error {};
            \\
            \\pub fn solvePartOne(input: String) Error!u32 {
            \\    _ = input;
            \\    return 0;
            \\}
            \\
            \\pub fn solvePartTwo(input: String) Error!u32 {
            \\    _ = input;
            \\    return 0;
            \\}
            \\
        );
        try fileWriter.flush();
    }

    {
        const inputFileName = args.next() orelse try std.fmt.allocPrint(init.arena.allocator(), "inputs/{s}/{s}.txt", .{ year, day });
        var file = try std.Io.Dir.cwd().createFile(io, inputFileName, .{});
        defer file.close(io);
        var fileWriter = file.writer(io, &fileWriter_buffer);
        try fileWriter.interface.print("TODO: replace with actual problem input for {s}-{s}\n", .{ year, day });
        try fileWriter.flush();
    }

    {
        const rootFileName = args.next() orelse try std.fmt.allocPrint(init.arena.allocator(), "src/root.zig", .{});
        var file = try std.Io.Dir.cwd().openFile(io, rootFileName, .{ .mode = .read_write });
        defer file.close(io);
        var fileReader_buffer: [512]u8 = undefined;
        var fileWriter = file.writer(io, &fileWriter_buffer);
        var fileReader = file.reader(io, &fileReader_buffer);
        var foundAocLines = false;
        var wroteAocLine = false;
        var alreadyThere = false;
        const aocLine = try std.fmt.allocPrint(init.arena.allocator(), "pub const aoc_{s}_{s} = @import(\"aoc_{s}_{s}.zig\");\n", .{ year, day, year, day });
        defer init.arena.allocator().free(aocLine);

        var bytesToWrite = std.ArrayList(u8).empty;
        defer bytesToWrite.deinit(init.arena.allocator());

        while (fileReader.interface.takeDelimiterInclusive('\n') catch null) |line| {
            if (std.mem.startsWith(u8, line, "pub const aoc_")) {
                if (std.mem.eql(u8, aocLine, line)) {
                    alreadyThere = true;
                }
                foundAocLines = true;
            } else if (foundAocLines and !wroteAocLine and !alreadyThere) {
                try bytesToWrite.appendSlice(init.arena.allocator(), aocLine);
                wroteAocLine = true;
            }
            try bytesToWrite.appendSlice(init.arena.allocator(), line);
        }

        try fileWriter.interface.writeAll(bytesToWrite.items);
        try fileWriter.flush();
    }
}
