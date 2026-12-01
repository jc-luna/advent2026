const std = @import("std");
const mem = std.mem;

const io = std.testing.io;
const day01 = @import("./solve.zig");

// yea it breaks in the test env cuz im not sure how stuff is aligned here?
test "given case read" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    const alloc = arena.allocator();
    defer arena.deinit();

    var test_arr = try day01.arrayListFromFile(alloc, io, "../data/day01_test.txt");
    defer test_arr.deinit(alloc);

    try std.testing.expect(test_arr.items.len == 21);

    var test_freqs = try day01.frequencyMap(alloc, test_arr);
    test_freqs.deinit();

    const top_three = try day01.topThreeCommons(test_freqs);
    try std.testing.expect(mem.eql(u16, &top_three, &[_]u16{ 76, 57, 43, }));
}

test "given verify" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    const alloc = arena.allocator();
    defer arena.deinit();

    const num = try day01.solve(alloc, io, "src/day01/test_data.txt");
    try std.testing.expectEqual(num[0], 186276);
}
