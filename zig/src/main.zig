const std = @import("std");
const Advent = @import("Advent");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const alloc = init.arena.allocator();

    const nums = try Advent.day01.solve(alloc, io, "../data/day01.txt");
    std.debug.print("max product was {}\n", .{nums[0]});
    std.debug.print("product was {}\n", .{nums[1]});
}
