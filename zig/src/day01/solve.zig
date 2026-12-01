const std = @import("std");
const mem = std.mem;
const math = std.math;
const Allocator = mem.Allocator;
const ArrayList = std.ArrayList;
const AutoHashMap = std.AutoHashMap;
const Io = std.Io;

pub fn arrayListFromFile(alloc: Allocator, io: Io, fwhere: []const u8) !ArrayList(u16) {
    const f = try Io.Dir.openFile(.cwd(), io, fwhere, .{ .mode = .read_only });
    defer f.close(io);

    var buf: [1024]u8 = @splat(0);
    var reader = f.reader(io, &buf);
    var read = &reader.interface;

    var arr: ArrayList(u16) = .empty;
    while (read.takeDelimiter('\n')) |full_line| {
        const line = full_line orelse break;
        if (line.len < 1) { continue; }

        var parsed: u16 = 0;
        const narrow_size: u8 = @intCast(line.len - 1);
        var place: u16 = math.pow(u16, 10, narrow_size);

        for (line) |c| {
            if (c < 48) { continue; }
            const really = c - 48;
            parsed += (place * really);
            place /= 10;
        }

        try arr.append(alloc, parsed);
    }
    else |_| { }

    return arr;
}

pub fn frequencyMap(alloc: Allocator, arr: ArrayList(u16)) !AutoHashMap(u16, u16) {
    var freqs: AutoHashMap(u16, u16) = .init(alloc);

    for (arr.items) |item| {
        const fetched = try freqs.fetchPut(item, 1);
        if (fetched) |entry| {
            const freq: u16 = entry.value + 1;
            try freqs.put(item, freq);
        }
    }

    return freqs;
}

pub fn topThreeCommons(freqs: AutoHashMap(u16, u16)) ![3]u16 {
    var top_nums: [3]u16 = @splat(0);
    var top_freqs: [3]u16 = @splat(0);
    var it = freqs.iterator();

    while (it.next()) |entry| {
        const freq = entry.value_ptr.*;
        const min_freq_idx = mem.findMin(u16, &top_freqs);
        const min_freq = top_freqs[min_freq_idx];
        if (min_freq < freq) {
            top_freqs[min_freq_idx] = freq;
            top_nums[min_freq_idx] = entry.key_ptr.*;
        }
    }

    return top_nums;
}

pub fn botThreeCommons(freqs: AutoHashMap(u16, u16)) ![3]u16 {
    var bot_nums: [3]u16 = @splat(0);
    var bot_freqs: [3]u16 = @splat(0);
    var it = freqs.iterator();

    for (0..3) |i| {
        const entry = it.next().?;
        bot_nums[i] = entry.key_ptr.*;
        bot_freqs[i] = entry.value_ptr.*;
    }

    while (it.next()) |entry| {
        const freq = entry.value_ptr.*;
        const max_freq_idx = mem.findMax(u16, &bot_freqs);
        const max_freq = bot_freqs[max_freq_idx];
        if (max_freq > freq) {
            bot_freqs[max_freq_idx] = freq;
            bot_nums[max_freq_idx] = entry.key_ptr.*;
        }
    }

    return bot_nums;
}

pub fn solve(alloc: Allocator, io: Io, fname: []const u8) ![2]u64 {
    var arr = try arrayListFromFile(alloc, io, fname);
    defer arr.deinit(alloc);

    var freqs = try frequencyMap(alloc, arr);
    defer freqs.deinit();

    const tops = try topThreeCommons(freqs);
    const tops0: u64 = @intCast(tops[0]);
    const tops1: u64 = @intCast(tops[1]);
    const tops2: u64 = @intCast(tops[2]);

    const bots = try botThreeCommons(freqs);
    const bots0: u64 = @intCast(bots[0]);
    const bots1: u64 = @intCast(bots[1]);
    const bots2: u64 = @intCast(bots[2]);

    return .{ tops0 * tops1 * tops2, bots0 * bots1 * bots2, };
}
