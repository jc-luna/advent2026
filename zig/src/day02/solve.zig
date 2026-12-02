const std = @import("std");
const Io = std.Io;
const ArrayList = std.ArrayList;
const Allocator = std.mem.Allocator;

pub const LocomotionResult = struct {
    dist: u16,
    new_loc: u8,
};

pub fn relLocInChunk(loc: u8) ?u8 {
    return switch (loc) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => null,
    };
}

/// What if algebra was spelled alge bruh That would be cool I think:
/// in: x1, x2
/// make: dx -> x2 - x1, move by a wraparound thing
/// x1 + wraparound -> x2
pub fn locomote(loc: u8, instruction: u8) LocomotionResult {
    const target: i8 = @intCast(relLocInChunk(instruction).?);
    const now: i8 = @intCast(relLocInChunk(loc).?);
    const dx = target - now;

    const dist = blk: {
        if (dx <= 0) { break    :blk 6 + dx; }
        else { break            :blk dx; }
    };

    return .{
        .dist = @intCast(dist),
        .new_loc = instruction,
    };
}

pub fn locomoteFromInstructions(io: Io, fname: []const u8) !LocomotionResult {
    const f = try Io.Dir.openFile(.cwd(), io, fname, .{ .mode = .read_only });
    defer f.close(io);

    var buf: [256]u8 = @splat(0);
    var reader = f.reader(io, &buf);
    var read = &reader.interface;

    var dist: u16 = 0;
    var loc: u8 = 'r';
    while (true) {
        var sliced: [1]u8 = .{ 0, };
        read.readSliceAll(&sliced) catch |err| switch (err) {
            error.EndOfStream => { break; },
            else => { return err; },
        };

        const c: u8 = sliced[0];
        _ = relLocInChunk(c) orelse break;
        const moved = locomote(loc, c);

        dist += moved.dist;
        loc = moved.new_loc;
    }

    return .{ .dist = dist, .new_loc = loc, };
}

fn countFromReader(reader: *Io.Reader, c: u8) !u64 {
    var ct: u64 = 0;

    while (true) {
        var sliced: [1]u8 = .{ 0, };
        reader.readSliceAll(&sliced) catch |err| switch (err) {
            error.EndOfStream => { break; },
            else => { return err; },
        };

        if (c == sliced[0]) { ct += 1; }
    }

    return ct;
}

pub fn rearrangeInstructions(alloc: Allocator, io: Io, fname: []const u8) !ArrayList(u8) {
    const f = try Io.Dir.openFile(.cwd(), io, fname, .{ .mode = .read_only });
    defer f.close(io);

    const len = try f.length(io);
    var arr: ArrayList(u8) = .empty;
    try arr.resize(alloc, len);

    var seek: u64 = 0;
    for ([_]u8{'r', 'v', 'b', 'g', 'y', 'o'}) |c| {
        var buf: [256]u8 = @splat(0);
        var reader = f.reader(io, &buf);
        const read = &reader.interface;
        const ct = try countFromReader(read, c);
        if (ct == 0) continue;
        _ = relLocInChunk(c) orelse break;

        for (seek..seek+ct) |i| {
            arr.items[i] = c;
        }
        seek += ct;
    }

    return arr;
}

pub fn rearrangeAndLocomote(alloc: Allocator, io: Io, fname: []const u8) !LocomotionResult {
    var arranged = try rearrangeInstructions(alloc, io, fname);
    defer arranged.deinit(alloc);

    var dist: u16 = 0;
    var loc: u8 = 'r';
    for (arranged.items) |c| {
        _ = relLocInChunk(c) orelse break;
        const result = locomote(loc, c);
        dist += result.dist;
        loc = result.new_loc;
    }

    return .{ .dist = dist, .new_loc = loc, };
}
