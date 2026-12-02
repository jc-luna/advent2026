const std = @import("std");
const Advent = @import("Advent");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const alloc = init.arena.allocator();

    //const nums = try Advent.day01.solve(alloc, io, "../data/day01.txt");
    //std.debug.print("max product was {}\n", .{nums[0]});
    //std.debug.print("product was {}\n", .{nums[1]});
    
    const day02 = "../data/day02.txt";
    const moved = try Advent.day02.locomoteFromInstructions(io, day02);
    std.debug.print("moved by {}\n", .{moved.dist});

    const rearranged = try Advent.day02.rearrangeAndLocomote(alloc, io, day02);
    std.debug.print("moved after rearrange by {}\n", .{rearranged.dist});
}
