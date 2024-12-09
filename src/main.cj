package sha256
import std.crypto.digest.*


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
    return 0
}