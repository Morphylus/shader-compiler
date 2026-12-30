const std = @import("std");

pub const Token = union(enum) {
    newline,
    number: []const u8,
    ident: []const u8,
    // Keywords
    if_,
    else_,
    while_,
    then_,
    let_,
    r_,
    g_,
    b_,
    a_,
    // Operators
    eq,
    plus,
    minus,
    asterisk,
    slash,
    eqeq,
    neq,
    lt,
    lteq,
    gt,
    gteq,

    const keywords = std.StaticStringMap(Token).initComptime(.{
        .{ "if", .if_ },
        .{ "else", .else_ },
        .{ "while", .while_ },
        .{ "then", .then_ },
        .{ "let", .let_ },
        .{ "r", .r_ },
        .{ "g", .g_ },
        .{ "b", .b_ },
        .{ "a", .a_ },
    });

    pub fn keyword(text: []const u8) ?Token {
        return keywords.get(text);
    }
};
