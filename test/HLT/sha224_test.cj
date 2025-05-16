// 3rd_party_lib:sha256-cj/target/release/sha256

import sha256.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Sha224Test {
    // ASCII测试
    @TestCase
    func TestEmptyString() {
        var input = ""
        var expect = "d14a028c2a3a2bc9476102bb288234c415a2b01f828ea62ac5b3e42f"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    @TestCase
    func TestQuickBrownFoxDot() {
        var input = "The quick brown fox jumps over the lazy dog."
        var expect = "619cba8e8e05826e9b8c519c0a5c68f4fb653e8a3d8aa04bb2c8cd4c"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    // UTF8测试
    @TestCase
    func TestChineseCharacters() {
        var input = "中文"
        var expect = "dfbab71afdf54388af4d55f8bd3de8c9b15e0eb916bf9125f4a959d4"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    @TestCase
    func TestAccentedCharacters() {
        var input = "aécio"
        var expect = "d12841cafd89c534924a839e62bf35a2b5f3717b7802eb19bd8d8e15"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    // 特殊长度测试
    @TestCase
    func TestSpecialLength60() {
        var input = "0123456780123456780123456780123456780123456780123456780"
        var expect = "bc4a354d66f3cff4bc6dd6a88fbb0435cede7fd5fe94da0760cb1924"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    @TestCase
    func TestSpecialLength61() {
        var input = "01234567801234567801234567801234567801234567801234567801"
        var expect = "2f148f757d1295784a7c69bf328b8bf827a536669e132234cd6f50e7"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    // 数组测试
    @TestCase
    func TestEmptyArray() {
        var input : Array<UInt8> = []
        var expect = "d14a028c2a3a2bc9476102bb288234c415a2b01f828ea62ac5b3e42f"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    @TestCase
    func TestLongByteArray() {
        var input : Array<UInt8> = [84, 104, 101, 32, 113, 117, 105, 99, 107, 32, 98, 114, 111, 119, 110, 32, 
                                   102, 111, 120, 32, 106, 117, 109, 112, 115, 32, 111, 118, 101, 114, 32, 
                                   116, 104, 101, 32, 108, 97, 122, 121, 32, 100, 111, 103]
        var expect = "730e109bd7a8a32b1cb9d9a09aa2325d2430587ddbc0c38bad911525"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    // 长文本测试
    @TestCase
    func TestLongText() {
        var input = "The MD5 message-digest algorithm is a widely used cryptographic hash function producing " +
                   "a 128-bit (16-byte) hash value, typically expressed in text format as a 32 digit " +
                   "hexadecimal number. MD5 has been utilized in a wide variety of cryptographic applications, " +
                   "and is also commonly used to verify data integrity."
        var expect = "4d97e15967391d2e846ea7d21bb480efadbae5868b731e7cc6267006"
        let sha224 = Sha224()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }
    @TestCase
    func testArrayBuffer(): Unit {
        let sha224 = Sha224()
        sha224.update("hello")
        let buffer = sha224.arrayBuffer()
        let target: Array<UInt8> = [234, 9, 174, 156, 198, 118, 140, 80, 252, 238, 144, 62, 208, 84, 85, 110, 91, 252, 131, 71, 144, 127, 18, 89, 138, 162, 65, 147]
        @Assert(buffer, target)
    }
}