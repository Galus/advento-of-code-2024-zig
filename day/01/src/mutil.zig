const std = @import("std");

pub fn printArrayList(list: anytype) !void {
    // const T = @TypeOf(list.items[0]);
    for (list.items) |x| {
        std.debug.print("{},", .{x});
    }
    std.debug.print("\n", .{});
}

pub fn sortAsc(list: anytype) !void {
    std.mem.sort(i32, list.items, {}, comptime std.sort.asc(i32));
}
