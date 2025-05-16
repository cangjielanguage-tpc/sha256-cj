// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import sha256.*
import std.unittest.*
import std.unittest.testmacro.*


main(): Int64 {
    let a = Sha256()
    a.update("hello world")
    let b = a.hex()
    println(a.digest())
    let c = Sha224()

    println(b)
    c.update("hello world")
    let d = c.hex()
    println(d)
    println(c.digest())
    let message = ""
    let bytes = message.toArray()
    println(bytes)

    let sha256 = Sha256()
    sha256.update("hello")
    let buffer = sha256.arrayBuffer()
    println(buffer)
    return 0
}