package sha256
import std.crypto.digest.*


main(): Int64 {
    let a = Sha256()
    a.update("")
    let b = a.hex()
    println(a.digest())
    let c = Sha224()

    println(b)
    c.update("helloworld")
    let d = c.hex()
    println(d)
    println(c.digest())
    let message = ""
    let bytes = message.toArray()
    println(bytes)
    return 0
}