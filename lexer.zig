const std = @import("std");
const Allocator = std.mem.Allocator;

const Lexer = struct {
    source: []const u8,
    curr_char: ?u8,
    curr_pos: usize,

    pub fn init(source: []const u8) !Lexer {
        if (source.len < 1) {
            return error.InputTooShort;
        }

        return Lexer{ .source = source, .curr_char = source[0], .curr_pos = 0 };
    }

    pub fn next_char(self: *Lexer) void {
        self.curr_pos += 1;

        if (self.curr_pos >= self.source.len) {
            self.curr_char = null;
        } else {
            self.curr_char = self.source[self.curr_pos];
        }
    }

    pub fn peek(self: *const Lexer) ?u8 {
        if (self.curr_pos + 1 >= self.source.len) {
            return null;
        }
        return self.source[self.curr_pos + 1];
    }
};

test "lexer works correctly" {
    try std.testing.expectError(error.InputTooShort, Lexer.init(""));
    var lexer = try Lexer.init("x = 5;");
    try std.testing.expect(lexer.curr_char == 'x');
    try std.testing.expect(lexer.peek() == ' ');
    lexer.next_char();
    try std.testing.expect(lexer.curr_char == ' ');
    try std.testing.expect(lexer.peek() == '=');
    lexer.next_char();
    try std.testing.expect(lexer.curr_char == '=');
    try std.testing.expect(lexer.peek() == ' ');
    lexer.next_char();
    try std.testing.expect(lexer.curr_char == ' ');
    try std.testing.expect(lexer.peek() == '5');
    lexer.next_char();
    try std.testing.expect(lexer.curr_char == '5');
    try std.testing.expect(lexer.peek() == ';');
    lexer.next_char();
    try std.testing.expect(lexer.curr_char == ';');
    try std.testing.expect(lexer.peek() == null);
    lexer.next_char();
    try std.testing.expect(lexer.curr_char == null);
    try std.testing.expect(lexer.peek() == null);
}
