// This Node.js script shows how to call Zig code compiled to WebAssembly.
// It loads `math.wasm` (built from math.zig) and calls the exported functions.

const fs = require("fs");
const path = require("path");

// Resolve the path to the compiled WebAssembly module.
const wasmPath = path.join(__dirname, "math.wasm");

// Read the .wasm file into a buffer.
const wasmBuffer = fs.readFileSync(wasmPath);

// Instantiate the WebAssembly module.
WebAssembly.instantiate(wasmBuffer).then((wasmModule) => {
    // Exports object contains the functions we marked as `export` in Zig.
    const { add, mul, mul_add } = wasmModule.instance.exports;

    console.log("Zig + JS integration demo:");
    console.log("add(2, 3)      =", add(2, 3));        // 5
    console.log("mul(4, 5)      =", mul(4344, 524546));        // 20
    console.log("mul_add(2, 3, 4) =", mul_add(2, 3, 4)); // 10
}).catch((err) => {
    console.error("Failed to load WebAssembly module:", err);
});

