// This Zig file defines simple functions that will be compiled to WebAssembly
// and then called from JavaScript.
//
// IMPORTANT: we use the `export` keyword so the functions are visible
// from the generated .wasm module.

// Add two 32-bit integers and return the result.
export fn add(a: i32, b: i32) i32 {
    return a + b;
}

// Multiply two 32-bit integers and return the result.
export fn mul(a: i32, b: i32) i32 {
    return a * b;
}

// A slightly more interesting function: computes (a * b) + c.
export fn mul_add(a: i32, b: i32, c: i32) i32 {
    return a * b + c;
}

