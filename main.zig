const std = @import("std");

// Entry point of the program.
// This function will start the HTTP server and never returns
// unless there is an error.
pub fn main() !void {
    // Parse a TCP address for localhost on port 8080.
    // We will bind our HTTP server to this address.
    const address = try std.net.Address.parseIp4("127.0.0.1", 8080);

    // Start listening for incoming TCP connections.
    // The returned "server" object owns the listening socket.
    var server = try address.listen(.{});
    defer server.deinit();

    // Simple log message so we know the server is running.
    std.debug.print("Listening on http://127.0.0.1:8080\n", .{});

    // Main loop of the server.
    // This loop runs forever and accepts one TCP connection at a time.
    while (true) {
        // Accept a new TCP connection from a client (e.g. a browser or curl).
        const conn = try server.accept();

        // Handle the connection.
        // In a more advanced server, you could spawn a thread or a task here.
        handleConnection(conn) catch |err| {
            std.log.err("error while handling connection: {any}", .{err});
        };
    }
}

// Represent the different routes our small API can handle.
const Route = enum {
    root,
    hello,
    time,
    not_found,
};

// Small helper that maps a URL path (like "/hello") to a Route value.
fn matchRoute(path: []const u8) Route {
    if (std.mem.eql(u8, path, "/")) return .root;
    if (std.mem.eql(u8, path, "/hello")) return .hello;
    if (std.mem.eql(u8, path, "/time")) return .time;
    return .not_found;
}

// Handle a single TCP connection.
// It reads one HTTP request from the connection, routes it,
// and writes a HTTP response back.
fn handleConnection(conn: std.net.Server.Connection) !void {
    // Make sure the underlying stream is always closed when we return.
    defer conn.stream.close();

    // A small fixed-size buffer used by std.http.Server to parse the request.
    var buffer: [1024]u8 = undefined;

    // Initialize an HTTP server object for this single TCP connection.
    var http_server = std.http.Server.init(conn, &buffer);

    // Read the HTTP request head (method, path, headers).
    var req = try http_server.receiveHead();

    const method = req.head.method;
    const path = req.head.target;

    // For this example, we only care about GET requests.
    if (method != .GET) {
        const body = "Method Not Allowed\n";
        return req.respond(body, .{
            .status = .method_not_allowed,
        });
    }

    // Decide which route we are serving based on the path.
    const route = matchRoute(path);

    // Dispatch to the correct handler for the chosen route.
    return switch (route) {
        .root => handleRoot(&req),
        .hello => handleHello(&req),
        .time => handleTime(&req),
        .not_found => handleNotFound(&req),
    };
}

// Handler for GET /
// Returns a small JSON document describing the API.
fn handleRoot(req: *std.http.Server.Request) !void {
    const body =
        \\{
        \\  "message": "Welcome to the Zig API example",
        \\  "routes": ["/", "/hello", "/time"]
        \\}
    ;

    try req.respond(body, .{
        .status = .ok,
    });
}

// Handler for GET /hello
// Returns a friendly greeting.
fn handleHello(req: *std.http.Server.Request) !void {
    const body =
        \\{
        \\  "message": "Hello from Zig!"
        \\}
    ;

    try req.respond(body, .{
        .status = .ok,
    });
}

// Handler for GET /time
// Returns the current time in milliseconds since the Unix epoch.
fn handleTime(req: *std.http.Server.Request) !void {
    const now_ms: i128 = @intCast(std.time.milliTimestamp());

    var buffer: [128]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buffer);
    const writer = stream.writer();

    // Build a very small JSON object with the current time.
    try writer.print("{{\"now_ms\": {}}}", .{now_ms});

    const body = stream.getWritten();

    try req.respond(body, .{
        .status = .ok,
    });
}

// Handler used when the route is not recognized.
fn handleNotFound(req: *std.http.Server.Request) !void {
    const body =
        \\{
        \\  "error": "Route not found"
        \\}
    ;

    try req.respond(body, .{
        .status = .not_found,
    });
}
