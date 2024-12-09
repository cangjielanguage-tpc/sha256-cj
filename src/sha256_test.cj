package sha256

@Test
public class Sha256Test {
    // ASCII测试
    @TestCase
    func TestEmptyString() {
        var input = ""
        var expect = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        let sha256 = Sha256()
        sha256.update(input)
        var result = sha256.hex()
        @Expect(expect, result)
    }

    @TestCase
    func TestQuickBrownFox() {
        var input = "The quick brown fox jumps over the lazy dog"
        var expect = "d7a8fbb307d7809469ca9abcb0082e4f8d5651e46d3cdb762d02d0bf37c9e592"
        let sha256 = Sha256()
        sha256.update(input)
        var result = sha256.hex()
        @Expect(expect, result)
    }

    // UTF8测试
    @TestCase
    func TestChineseCharacters() {
        var input = "中文"
        var expect = "72726d8818f693066ceb69afa364218b692e62ea92b385782363780f47529c21"
        let sha256 = Sha256()
        sha256.update(input)
        var result = sha256.hex()
        @Expect(expect, result)
    }

    @TestCase
    func TestAccentedCharacters() {
        var input = "aécio"
        var expect = "53196d1acfce0c4b264e01e8018c989d571351f59e33f055f76ff15b4f0516c6"
        let sha256 = Sha256()
        sha256.update(input)
        var result = sha256.hex()
        @Expect(expect, result)
    }

    // 特殊长度测试
    @TestCase
    func TestSpecialLength60() {
        var input = "0123456780123456780123456780123456780123456780123456780"
        var expect = "5e6b963e2b6444dab8544beab8532850cef2a9d143872a6a5384abe37e61b3db"
        let sha256 = Sha256()
        sha256.update(input)
        var result = sha256.hex()
        @Expect(expect, result)
    }

    // 数组测试
    @TestCase
    func TestEmptyArray() {
        var input : Array<UInt8> = []
        var expect = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        let sha224 = Sha256()
        sha224.update(input)
        var result = sha224.hex()
        @Expect(expect, result)
    }

    @TestCase
    func TestByteArray() {
        var input : Array<UInt8> = [211, 212]
        var expect = "182889f925ae4e5cc37118ded6ed87f7bdc7cab5ec5e78faef2e50048999473f"
        let sha256 = Sha256()
        sha256.update(input)
        var result = sha256.hex()
        @Expect(expect, result)
    }

    // 长文本测试
    @TestCase
    func TestLongText() {
        var input = "The MD5 message-digest algorithm is a widely used cryptographic hash function producing a 128-bit (16-byte) hash value, typically expressed in text format as a 32 digit hexadecimal number. MD5 has been utilized in a wide variety of cryptographic applications, and is also commonly used to verify data integrity."
        var expect = "54e73d89e1924fdcd056390266a983924b6d6d461e9470b6cd50bbaf69b5c54c"
        let sha256 = Sha256()
        sha256.update(input)
        var result = sha256.hex()
        @Expect(expect, result)
    }
}