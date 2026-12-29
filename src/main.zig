const std = @import("std");
const builtin = @import("builtin");
const Io = std.Io;
const String = []const u8;

const aoc = @import("aoc");

const Error = error{
    MissingArgument,
    MissingInputFile,
    InvalidDay,
    InvalidYear,
    InvalidPart,
    InputTooLarge,
};

const Part = enum {
    One,
    Two,
    fn parse(part: String) ?Part {
        if (std.mem.eql(u8, part, "One") or std.mem.eql(u8, part, "one")) {
            return .One;
        } else if (std.mem.eql(u8, part, "Two") or std.mem.eql(u8, part, "two")) {
            return .Two;
        } else return null;
    }
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    var stderr_buffer: [1024]u8 = undefined;
    var stderr_file_writer: Io.File.Writer = .init(.stderr(), io, &stderr_buffer);
    const stderr_writer = &stderr_file_writer.interface;

    var inputBuffer: [9192 * 8]u8 = undefined; // TODO parameterize via CLI to handle all inputs size
    var readBuffer: [512]u8 = undefined;

    var workingBuffer: [40_000_000]u8 = undefined; // Buffer passed to solvers as working memory, TODO parameterize via CLI

    var args = if (builtin.os.tag == .windows) try init.minimal.args.iterateAllocator(init.arena.allocator()) else init.minimal.args.iterate();
    defer {
        if (builtin.os.tag == .windows) args.deinit();
    }
    _ = args.next() orelse return Error.MissingArgument; // skip program name
    const year = args.next() orelse {
        try stderr_writer.writeAll("Missing year\n");
        try stderr_writer.flush();
        return Error.MissingArgument;
    };
    const day = args.next() orelse {
        try stderr_writer.writeAll("Missing day\n");
        try stderr_writer.flush();
        return Error.MissingArgument;
    };
    const part = if (args.next()) |part| blk: {
        break :blk Part.parse(part) orelse return Error.InvalidPart;
    } else return Error.MissingArgument;

    if (std.mem.eql(u8, year, "2017")) {
        if (std.mem.eql(u8, day, "01")) {
            const filename = args.next() orelse "inputs/2017/01.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];

            const result = if (part == .One) try aoc.aoc_2017_01.solvePartOne(line) else try aoc.aoc_2017_01.solvePartTwo(line);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "02")) {
            const filename = args.next() orelse "inputs/2017/02.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];

            const result = if (part == .One) try aoc.aoc_2017_02.solvePartOne(line) else try aoc.aoc_2017_02.solvePartTwo(line);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "03")) {
            const filename = args.next() orelse "inputs/2017/03.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            const result = if (part == .One) try aoc.aoc_2017_03.solvePartOne(line) else try aoc.aoc_2017_03.solvePartTwo(line, &workingBuffer);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "04")) {
            const filename = args.next() orelse "inputs/2017/04.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            const result = if (part == .One) try aoc.aoc_2017_04.solvePartOne(line, &workingBuffer) else try aoc.aoc_2017_04.solvePartTwo(line, &workingBuffer);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "05")) {
            const filename = args.next() orelse "inputs/2017/05.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            const result = if (part == .One) try aoc.aoc_2017_05.solvePartOne(line, &workingBuffer) else try aoc.aoc_2017_05.solvePartTwo(line, &workingBuffer);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "06")) {
            const filename = args.next() orelse "inputs/2017/06.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            const result = if (part == .One) try aoc.aoc_2017_06.solvePartOne(line, &workingBuffer) else try aoc.aoc_2017_06.solvePartTwo(line, &workingBuffer);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "07")) {
            const filename = args.next() orelse "inputs/2017/07.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            switch (part) {
                .One => {
                    const result = try aoc.aoc_2017_07.solvePartOne(line, &workingBuffer);
                    try stdout_writer.print("{s}\n", .{result});
                },
                .Two => {
                    const result = try aoc.aoc_2017_07.solvePartTwo(line, &workingBuffer);
                    try stdout_writer.print("{d}\n", .{result});
                },
            }
        } else if (std.mem.eql(u8, day, "08")) {
            const filename = args.next() orelse "inputs/2017/08.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            var fba = std.heap.FixedBufferAllocator.init(&workingBuffer);
            defer fba.reset();
            const result = if (part == .One) try aoc.aoc_2017_08.solvePartOne(line, fba.allocator()) else try aoc.aoc_2017_08.solvePartTwo(line, fba.allocator());
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "09")) {
            const filename = args.next() orelse "inputs/2017/09.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            const result = if (part == .One) try aoc.aoc_2017_09.solvePartOne(line) else try aoc.aoc_2017_09.solvePartTwo(line);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "10")) {
            const filename = args.next() orelse "inputs/2017/10.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            var fba = std.heap.FixedBufferAllocator.init(&workingBuffer);
            defer fba.reset();
            switch (part) {
                .One => {
                    try stdout_writer.print("{d}\n", .{try aoc.aoc_2017_10.solvePartOne(line, 256)});
                },
                .Two => {
                    try stdout_writer.print("{x}\n", .{try aoc.aoc_2017_10.solvePartTwo(line)});
                },
            }
        } else if (std.mem.eql(u8, day, "11")) {
            const filename = args.next() orelse "inputs/2017/11.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            const result = if (part == .One) try aoc.aoc_2017_11.solvePartOne(line) else try aoc.aoc_2017_11.solvePartTwo(line);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "12")) {
            const filename = args.next() orelse "inputs/2017/12.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            var fba = std.heap.FixedBufferAllocator.init(&workingBuffer);
            defer fba.reset();
            const result = if (part == .One) try aoc.aoc_2017_12.solvePartOne(line, fba.allocator()) else try aoc.aoc_2017_12.solvePartTwo(line, fba.allocator());
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "13")) {
            const filename = args.next() orelse "inputs/2017/13.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            var fba = std.heap.FixedBufferAllocator.init(&workingBuffer);
            defer fba.reset();
            const result = if (part == .One) try aoc.aoc_2017_13.solvePartOne(line, fba.allocator()) else try aoc.aoc_2017_13.solvePartTwo(line, fba.allocator());
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "14")) {
            const filename = args.next() orelse "inputs/2017/14.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            var fba = std.heap.FixedBufferAllocator.init(&workingBuffer);
            defer fba.reset();
            const result = if (part == .One) try aoc.aoc_2017_14.solvePartOne(line, fba.allocator()) else try aoc.aoc_2017_14.solvePartTwo(line, fba.allocator());
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "15")) {
            const filename = args.next() orelse "inputs/2017/15.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            const result = if (part == .One) try aoc.aoc_2017_15.solvePartOne(line) else try aoc.aoc_2017_15.solvePartTwo(line);
            try stdout_writer.print("{d}\n", .{result});
        } else if (std.mem.eql(u8, day, "16")) {
            const filename = args.next() orelse "inputs/2017/16.txt";
            var file = try std.Io.Dir.cwd().openFile(io, filename, .{ .mode = .read_only });
            defer file.close(io);

            var inputReader: std.Io.File.Reader = file.reader(io, &readBuffer);
            const inputLength = try inputReader.interface.readSliceShort(&inputBuffer);
            if (!inputReader.atEnd()) {
                return Error.InputTooLarge;
            }
            const line: aoc.aoc_2017_01.String = inputBuffer[0..inputLength];
            var fba = std.heap.FixedBufferAllocator.init(&workingBuffer);
            defer fba.reset();
            const result = if (part == .One) try aoc.aoc_2017_16.solvePartOne(line) else try aoc.aoc_2017_16.solvePartTwo(line, fba.allocator());
            try stdout_writer.print("{s}\n", .{result});
        } else {
            try stderr_writer.writeAll("Invalid day\n");
            try stderr_writer.flush();
            return Error.InvalidDay;
        }
    } else {
        try stderr_writer.print("Invalid year {s}\n", .{year});
        try stderr_writer.flush();
        return Error.InvalidYear;
    }

    // Don't forget to flush!
    try stdout_writer.flush();
}
