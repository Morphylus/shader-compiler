const std = @import("std");
const Lexer = @import("lexer.zig").Lexer;
const Token = @import("token.zig").Token;

const ParserError = error{InvalidToken};

pub const Parser = struct {
    lexer: *Lexer,
    curr_token: ?Token,
    peek_token: ?Token,

    pub fn init(lexer: *Lexer) !Parser {
        var parser = Parser{ .lexer = lexer, .curr_token = null, .peek_token = null };
        try parser.next_token();
        try parser.next_token();
        return parser;
    }

    // program ::= {statement}
    pub fn program(self: *Parser) !void {
        std.debug.print("PROGRAM\n", .{});
        while (self.curr_token) |_| {
            try self.statement();
        }
    }

    fn statement(self: *Parser) !void {
        if (self.check_token(.let_)) {
            std.debug.print("KEYWORD let\n", .{});
            try self.next_token();

            if (self.check_token(.ident)) {
                std.debug.print("IDENT {s}\n", .{self.curr_token.?.ident});
                try self.next_token();
            } else {
                return ParserError.InvalidToken;
            }

            if (self.check_token(.eq)) {
                try self.next_token();
            }

            try self.expression();
            try self.next_token();
        }

        try self.nl();
    }

    fn expression(self: *Parser) !void {
        _ = self;
        std.debug.print("EXPRESSION\n", .{});
    }

    fn nl(self: *Parser) !void {
        std.debug.print("NEWLINE\n", .{});

        try self.match(.newline);
        while (self.check_token(.newline)) {
            try self.next_token();
        }
    }

    fn match(self: *Parser, kind: std.meta.Tag(Token)) !void {
        if (!self.check_token(kind)) {
            return ParserError.InvalidToken;
        }
        try self.next_token();
    }

    fn check_token(self: *Parser, kind: std.meta.Tag(Token)) bool {
        const token = self.curr_token orelse return false;
        return token == kind;
    }

    fn next_token(self: *Parser) !void {
        self.curr_token = self.peek_token;
        self.peek_token = try self.lexer.get_token();
    }
};
