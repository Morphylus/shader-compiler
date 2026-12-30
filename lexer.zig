const std = @import("std");
const Token = @import("token.zig").Token;
const Allocator = std.mem.Allocator;

const LexerError = error{ InputTooShort, UnkownToken };

pub const Lexer = struct {
    source: []const u8,
    curr_char: ?u8,
    curr_pos: usize,

    pub fn init(source: []const u8) LexerError!Lexer {
        if (source.len < 1) {
            return LexerError.InputTooShort;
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

    fn match(self: *Lexer, expected: u8) bool {
        if (self.peek() != expected) return false;
        self.next_char();
        return true;
    }

    fn is_digit(char: ?u8) bool {
        return std.ascii.isDigit(char orelse return false);
    }

    fn is_char(char: ?u8) bool {
        return std.ascii.isAlphabetic(char orelse return false);
    }

    fn consume_number(self: *Lexer) LexerError!Token {
        const start_pos = self.curr_pos;

        while (is_digit(self.peek())) self.next_char();

        if (self.peek() == '.') {
            self.next_char();

            if (!is_digit(self.peek())) {
                return LexerError.UnkownToken;
            }

            while (is_digit(self.peek())) self.next_char();
        }

        return .{ .number = (self.source[start_pos .. self.curr_pos + 1]) };
    }

    fn consume_char(self: *Lexer) LexerError!Token {
        const start_pos = self.curr_pos;

        while (is_char(self.peek())) self.next_char();

        const text = self.source[start_pos .. self.curr_pos + 1];

        return Token.keyword(text) orelse .{ .ident = text };
    }

    pub fn get_token(self: *Lexer) LexerError!?Token {
        self.skip_whitespace();
        self.skip_comment();

        const char = self.curr_char orelse return null;

        const token: Token = switch (char) {
            '=' => if (self.match('=')) .eqeq else .eq,
            '>' => if (self.match('=')) .gteq else .gt,
            '<' => if (self.match('=')) .lteq else .lt,
            '!' => if (self.match('=')) .neq else return LexerError.UnkownToken,
            '+' => .plus,
            '-' => .minus,
            '*' => .asterisk,
            '/' => .slash,
            '\n' => .newline,
            '0'...'9' => try self.consume_number(),
            'a'...'z', 'A'...'Z' => try self.consume_char(),
            else => return LexerError.UnkownToken,
        };

        self.next_char();
        return token;
    }

    pub fn skip_comment(self: *Lexer) void {
        if (self.curr_char != '#') return;

        while (self.curr_char) |c| {
            if (c == '\n') break;
            self.next_char();
        }
    }

    pub fn skip_whitespace(self: *Lexer) void {
        while (self.curr_char == ' ' or self.curr_char == '\t' or self.curr_char == '\r') {
            self.next_char();
        }
    }
};

test "lexer finds keywords and identifiers" {
    var lexer = try Lexer.init("if+-123 foo*then/");
    try std.testing.expectEqualDeep(Token.if_, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.plus, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.minus, try lexer.get_token());
    try std.testing.expectEqualDeep(Token{ .number = "123" }, try lexer.get_token());
    try std.testing.expectEqualDeep(Token{ .ident = "foo" }, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.asterisk, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.then_, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.slash, try lexer.get_token());
}

test "lexer rgba are keywords" {
    var lexer = try Lexer.init("r g b a");
    try std.testing.expectEqualDeep(Token.r_, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.g_, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.b_, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.a_, try lexer.get_token());
}

test "lexer recognizes numbers" {
    var lexer = try Lexer.init("+-123 9.8654*/");
    try std.testing.expectEqualDeep(Token.plus, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.minus, try lexer.get_token());
    try std.testing.expectEqualDeep(Token{ .number = "123" }, try lexer.get_token());
    try std.testing.expectEqualDeep(Token{ .number = "9.8654" }, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.asterisk, try lexer.get_token());
    try std.testing.expectEqualDeep(Token.slash, try lexer.get_token());
}

test "lexer skips comments" {
    var lexer = try Lexer.init("+- # This is a comment!\n */");
    try std.testing.expectEqual(try lexer.get_token(), .plus);
    try std.testing.expectEqual(try lexer.get_token(), .minus);
    try std.testing.expectEqual(try lexer.get_token(), .newline);
    try std.testing.expectEqual(try lexer.get_token(), .asterisk);
    try std.testing.expectEqual(try lexer.get_token(), .slash);
}

test "lexer mutli character operators working" {
    var lexer = try Lexer.init("+- */ >>= = !=\n");
    try std.testing.expectEqual(try lexer.get_token(), .plus);
    try std.testing.expectEqual(try lexer.get_token(), .minus);
    try std.testing.expectEqual(try lexer.get_token(), .asterisk);
    try std.testing.expectEqual(try lexer.get_token(), .slash);
    try std.testing.expectEqual(try lexer.get_token(), .gt);
    try std.testing.expectEqual(try lexer.get_token(), .gteq);
    try std.testing.expectEqual(try lexer.get_token(), .eq);
    try std.testing.expectEqual(try lexer.get_token(), .neq);
    try std.testing.expectEqual(try lexer.get_token(), .newline);
}

test "lexer token retrieval works" {
    var lexer = try Lexer.init("+  -&");
    try std.testing.expectEqual(try lexer.get_token(), .plus);
    try std.testing.expectEqual(try lexer.get_token(), .minus);
    try std.testing.expectError(LexerError.UnkownToken, lexer.get_token());
}

test "lexer token newline works" {
    var lexer = try Lexer.init("+\n");
    try std.testing.expectEqual(try lexer.get_token(), .plus);
    try std.testing.expectEqual(try lexer.get_token(), .newline);
}

test "lexer character parsing works" {
    try std.testing.expectError(LexerError.InputTooShort, Lexer.init(""));
    var lexer = try Lexer.init("x = 5;");
    try std.testing.expectEqual(lexer.curr_char, 'x');
    try std.testing.expectEqual(lexer.peek(), ' ');
    lexer.next_char();
    try std.testing.expectEqual(lexer.curr_char, ' ');
    try std.testing.expectEqual(lexer.peek(), '=');
    lexer.next_char();
    try std.testing.expectEqual(lexer.curr_char, '=');
    try std.testing.expectEqual(lexer.peek(), ' ');
    lexer.next_char();
    try std.testing.expectEqual(lexer.curr_char, ' ');
    try std.testing.expectEqual(lexer.peek(), '5');
    lexer.next_char();
    try std.testing.expectEqual(lexer.curr_char, '5');
    try std.testing.expectEqual(lexer.peek(), ';');
    lexer.next_char();
    try std.testing.expectEqual(lexer.curr_char, ';');
    try std.testing.expectEqual(lexer.peek(), null);
    lexer.next_char();
    try std.testing.expectEqual(lexer.curr_char, null);
    try std.testing.expectEqual(lexer.peek(), null);
}
