const std = @import("std");

pub fn dk() !void {}

pub fn main() !void {

    // read input into two lists
    const cwd = std.fs.cwd();
    const file = try cwd.openFile("input", .{ .mode = .read_only });
    defer file.close();
    var buf: [1024]u8 = undefined;

    // This is bad because it creates a temporary std.fs.File.Reader
    // once you get the std.io.Reader struct from the x.interface field
    // the ptr to the sfF.Reader inside that struct disapears...
    // var interface = file.reader(&buf).interface;

    // You must always split to two lines
    var reader = file.reader(&buf); // so this does not deallocate
    var interface = &reader.interface;

    //const allocator = std.heap.page_allocator;
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator(); // Get the std.mem.Allocator interface
    defer _ = gpa.deinit();
    //const gpa = std.testing.allocator;
    //defer _ = gpa.deinit();

    var left: std.ArrayList(i32) = .empty;
    defer left.deinit(allocator);

    var right: std.ArrayList(i32) = .empty;
    defer right.deinit(allocator);

    //var sum = 0;
    while (interface.takeDelimiterExclusive('\n')) |line| {
        // std.debug.print("line: {s}\n", .{line});
        const lhs = try std.fmt.parseInt(i32, line[0..5], 10);
        try left.append(allocator, lhs);
        const rhs = try std.fmt.parseInt(i32, line[8..13], 10);
        try right.append(allocator, rhs);
        std.debug.print("lhs:  {d} rhs: {d}\n", .{ lhs, rhs });
    } else |err| {
        switch (err) {
            error.EndOfStream => {
                std.debug.print("End of stream\n", .{});
            },
            error.StreamTooLong => {
                return error.StreamTooLong;
            },
            else => return err,
        }
    }

    std.debug.print("Left Elements: \n", .{});
    for (left.items) |x| {
        std.debug.print("{},", .{x});
    }
    std.debug.print("\n", .{});

    std.debug.print("Right Elements: \n", .{});
    for (right.items) |x| {
        std.debug.print("{},", .{x});
    }
    std.debug.print("\n", .{});

    // sort each list
    std.mem.sort(i32, left.items, {}, comptime std.sort.asc(i32));
    std.mem.sort(i32, right.items, {}, comptime std.sort.asc(i32));

    std.debug.print("Right Sorted Elements: \n", .{});
    for (right.items) |x| {
        std.debug.print("{},", .{x});
    }
    std.debug.print("\n", .{});

    // create new diff list
    var diff_list: std.ArrayList(u32) = .empty;
    defer diff_list.deinit(allocator);

    // iterate over list to append to diff list
    const data_length: usize = left.items.len;
    var i: usize = 0;
    while (i < data_length) : (i += 1) {
        const diff: u32 = @abs(right.items[i] - left.items[i]);
        try diff_list.append(allocator, diff);
    }

    // return sum of diff list
    var sum: u32 = 0;
    for (diff_list.items) |x| {
        sum += x;
    }
    std.debug.print("Part 1 sum:  {d}\n", .{sum});

    // Part 2
    // two loops
    var p2_sum: i32 = 0;
    for (left.items) |l| {
        var count: i32 = 0;
        for (right.items) |r| {
            if (l == r) {
                count += 1;
            }
        }
        p2_sum += count * l;
    }

    std.debug.print("Part 2 sum:  {d}\n", .{p2_sum});
}

test "simple test" {
    const gpa = std.testing.allocator;
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa); // Try commenting this out and see if zig detects the memory leak!
    try list.append(gpa, 42);
    try std.testing.expectEqual(@as(i32, 42), list.pop());
}

test "fuzz example" {
    const Context = struct {
        fn testOne(context: @This(), input: []const u8) anyerror!void {
            _ = context;
            // Try passing `--fuzz` to `zig build test` and see if it manages to fail this test case!
            try std.testing.expect(!std.mem.eql(u8, "canyoufindme", input));
        }
    };
    try std.testing.fuzz(Context{}, Context.testOne, .{});
}
