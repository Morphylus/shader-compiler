const std = @import("std");
const Lexer = @import("lexer.zig").Lexer;
const Parser = @import("parser.zig").Parser;

const CompilerError = error{NotSufficientArguments};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    var arg_iter = init.minimal.args.iterate();
    _ = arg_iter.next();

    const path = arg_iter.next() orelse {
        return CompilerError.NotSufficientArguments;
    };

    const source = try std.Io.Dir.cwd().readFileAlloc(io, path, gpa, .limited(10 * 1024 * 1024));
    defer gpa.free(source);

    var lexer = try Lexer.init(source);
    var parser = try Parser.init(&lexer);
    try parser.program();
}
