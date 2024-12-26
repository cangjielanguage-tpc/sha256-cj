package sha256

public class Sha256 {
    private static let ERROR = "input is invalid type"

    private static let HEX_CHARS = "0123456789abcdef".split("")

    private static let EXTRA = [-2147483648, 8388608, 32768, 128]

    private static let SHIFT = [24, 16, 8, 0]

    private static let K = [0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4,
        0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
        0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da, 0x983e5152,
        0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138,
        0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70,
        0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5,
        0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa,
        0xa4506ceb, 0xbef9a3f7, 0xc67178f2]

    private var blocks: Array<Int64> = Array<Int64>(128) {_ => 0}

    private var h0: Int64 = 0

    private var h1: Int64 = 0

    private var h2: Int64 = 0

    private var h3: Int64 = 0

    private var h4: Int64 = 0

    private var h5: Int64 = 0

    private var h6: Int64 = 0

    private var h7: Int64 = 0

    private var block: Int64 = 0

    private var start: Int64 = 0

    private var bytes: Int64 = 0

    private var hBytes: Int64 = 0

    private var finalized: Bool = false

    private var hashed: Bool = false

    private var first: Bool = false

    private var lastByteIndex: Int64 = 0

    private func safeAdd(a: Int64, b: Int64): Int64 {
        if (a > 0 && b > 0 && a > Int64.Max - b) {
            // 正溢出
            return a - (Int64.Max - b + 1)
        } else if (a < 0 && b < 0 && a < Int64.Min - b) {
            // 负溢出
            return a - (Int64.Min - b - 1)
        } else {
            // 正常情况
            return a + b
        }
    }

    private func safeSubtract(a: Int64, b: Int64): Int64 {
        if (a > 0 && b < 0 && a > Int64.Max + b) {
            // 正溢出
            return a - (Int64.Max + b + 1)
        } else if (a < 0 && b > 0 && a < Int64.Min + b) {
            // 负溢出
            return a - (Int64.Min + b - 1)
        } else {
            // 正常情况
            return a - b
        }
    }

    private func custom_add(value1: Int64, value2: Int64, value3: Int64, value4: Int64, value5: Int64): Int64 {
        let temp1 = safeAdd(value1, value2)
        let temp2 = safeAdd(temp1, value3)
        let temp3 = safeAdd(temp2, value4)
        let result = safeAdd(temp3, value5)
        return result
    }

    private func custom_subtract(value1: Int64, value2: Int64, value3: Int64, value4: Int64, value5: Int64): Int64 {
        let temp1 = safeAdd(value1, value2)
        let temp2 = safeAdd(temp1, value3)
        let temp3 = safeSubtract(temp2, value4)
        let result = safeAdd(temp3, value5)
        return result
    }

    private func unsignedRightShift(value: Int64, shift: Int64): Int64 {
        if (shift == 0) {
            return value
        }
        if (value >= 0) {
            return value >> shift
        }
        // 对于负数先右移，然后加上最高位的补偿
        return (value >> shift) & (0x7FFFFFFF >> (shift - 1))
    }

    private func custom_rotate(value: Int64, shift_right: Int64, shift_left: Int64): Int64 {
        return (unsignedRightShift(value, shift_right) | (value << shift_left)) & 0xFFFFFFFF
    }

    /**
     * 初始化SHA256哈希计算器
     * 设置初始哈希值和状态变量
     */
    public init() {
        for (j in 1..17) {
            blocks[j] = 0
        }
        this.h0 = 0x6a09e667
        this.h1 = 0xbb67ae85
        this.h2 = 0x3c6ef372
        this.h3 = 0xa54ff53a
        this.h4 = 0x510e527f
        this.h5 = 0x9b05688c
        this.h6 = 0x1f83d9ab
        this.h7 = 0x5be0cd19

        this.block = 0
        this.bytes = 0
        this.hBytes = 0
        this.start = 0
        this.finalized = false
        this.hashed = false
        this.first = true
    }

    /**
     * 使用字符串更新哈希计算
     * 
     * @param message 输入需要计算哈希的字符串
     * @return 返回更新后的Sha256对象
     * @throws IllegalArgumentException 当输入为空时抛出异常
     */
    public func update(message: ?String): Sha256 {
        if (finalized) {
            return this
        }
        if (message.isNone()) {
            throw IllegalArgumentException(ERROR)
        }

        let bytes = message.getOrThrow().toArray() //StandardCharsets.UTF_8)
        return update(bytes)
    }

    /**
     * 使用字节数组更新哈希计算
     *
     * @param message 输入需要计算哈希的字节数组
     * @return 返回更新后的Sha256对象
     * @throws IllegalArgumentException 当输入为空时抛出异常
     */
    public func update(message: ?Array<UInt8>): Sha256 {
        if (finalized) {
            return this
        }
        if (message.isNone()) {
            throw IllegalArgumentException(ERROR)
        }

        var index = 0
        let length = Int64(message.getOrThrow().size)
        while (index < length) {
            if (hashed) {
                hashed = false
                blocks[0] = block
                // Arrays.fill(blocks, 1, 17, 0)
                blocks[1..17].fill(0)
            }
            var i = start
            while (index < length && i < 64) {
                blocks[unsignedRightShift(i, 2)] |= (Int64(message.getOrThrow()[index]) & 0xFF) << SHIFT[match (0) {
                        case _ =>
                            i++;
                            i - 1
                    } & 3]
                index++
            }
            this.lastByteIndex = i
            this.bytes += i - start
            if (i >= 64) {
                block = blocks[16]
                start = i - 64
                hash()
                hashed = true
            } else {
                start = i
            }
        }
        if (Int64(this.bytes) > 4294967295) {
            hBytes += Int64(Int64(this.bytes) / 4294967296 << 0)
            this.bytes = Int64(Int64(this.bytes) % 4294967296)
        }
        return this
    }

    /**
     * 完成哈希计算
     * 处理最后的数据块并设置终止标志
     */
    public func finalize(): Unit {
        if (finalized) {
            return
        }
        finalized = true
        let i = lastByteIndex
        blocks[16] = block
        blocks[i >> 2] |= EXTRA[i & 3]
        block = blocks[16]
        if (i >= 56) {
            if (!hashed) {
                hash()
            }
            blocks[0] = block
            blocks[1..17].fill(0)
        }
        blocks[14] = hBytes << 3 | bytes >> 29
        blocks[15] = bytes << 3
        hash()
    }
    /**
     * hash运算
     */
    private func hash(): Unit {
        var a = h0
        var b = h1
        var c = h2
        var d = h3
        var e = h4
        var f = h5
        var g = h6
        var h = h7
        let blocks = this.blocks
        var j: Int64 = 0
        var s0: Int64 = 0
        var s1: Int64 = 0
        var maj: Int64 = 0
        var t1: Int64 = 0
        var t2: Int64 = 0
        var ch: Int64 = 0
        var ab: Int64 = 0

        // 消息扩展
        for (j in 16..64) {
            // 修正消息扩展的计算
            let w15 = blocks[j - 15]
            let w2 = blocks[j - 2]
            s0 = (custom_rotate(w15, 7, 25) ^ custom_rotate(w15, 18, 14) ^ unsignedRightShift(w15, 3))
            s1 = (custom_rotate(w2, 17, 15) ^ custom_rotate(w2, 19, 13) ^ unsignedRightShift(w2, 10))
            blocks[j] = blocks[j - 16] + s0 + blocks[j - 7] + s1
            blocks[j] = blocks[j] & 0xFFFFFFFF // 确保32位
        }

        // 压缩函数
        j = 0
        while (j < 64) {
            s1 = custom_rotate(e, 6, 26) ^ custom_rotate(e, 11, 21) ^ custom_rotate(e, 25, 7)
            ch = (e & f) ^ ((!e) & g)
            t1 = h + s1 + ch + K[j] + blocks[j]
            s0 = custom_rotate(a, 2, 30) ^ custom_rotate(a, 13, 19) ^ custom_rotate(a, 22, 10)
            maj = (a & b) ^ (a & c) ^ (b & c)
            t2 = s0 + maj

            h = g
            g = f
            f = e
            e = (d + t1) & 0xFFFFFFFF
            d = c
            c = b
            b = a
            a = (t1 + t2) & 0xFFFFFFFF

            j++
        }

        // 更新哈希值
        this.h0 = (this.h0 + a) & 0xFFFFFFFF
        this.h1 = (this.h1 + b) & 0xFFFFFFFF
        this.h2 = (this.h2 + c) & 0xFFFFFFFF
        this.h3 = (this.h3 + d) & 0xFFFFFFFF
        this.h4 = (this.h4 + e) & 0xFFFFFFFF
        this.h5 = (this.h5 + f) & 0xFFFFFFFF
        this.h6 = (this.h6 + g) & 0xFFFFFFFF
        this.h7 = (this.h7 + h) & 0xFFFFFFFF
    }

    /**
     * 获取十六进制格式的哈希值
     *
     * @return 返回64字符的十六进制哈希字符串
     */
    public func hex(): String {
        this.finalize()

        var hexString = StringBuilder()
        let values = [h0, h1, h2, h3, h4, h5, h6, h7]

        for (value in values) {
            var i = 28
            while (i >= 0) {
                hexString.append(HEX_CHARS[(value >> i) & 0x0F])
                i -= 4
            }
        }

        return hexString.toString()
    }

    /**
     * 获取哈希值的字节数组
     *
     * @return 返回32字节的哈希值数组
     */
    public func digest(): Array<Byte> {
        finalize()
        return [UInt8((h0 >> 24) & 0xFF), UInt8((h0 >> 16) & 0xFF), UInt8((h0 >> 8) & 0xFF), UInt8(h0 & 0xFF),
            UInt8((h1 >> 24) & 0xFF), UInt8((h1 >> 16) & 0xFF), UInt8((h1 >> 8) & 0xFF), UInt8(h1 & 0xFF),
            UInt8((h2 >> 24) & 0xFF), UInt8((h2 >> 16) & 0xFF), UInt8((h2 >> 8) & 0xFF), UInt8(h2 & 0xFF),
            UInt8((h3 >> 24) & 0xFF), UInt8((h3 >> 16) & 0xFF), UInt8((h3 >> 8) & 0xFF), UInt8(h3 & 0xFF),
            UInt8((h4 >> 24) & 0xFF), UInt8((h4 >> 16) & 0xFF), UInt8((h4 >> 8) & 0xFF), UInt8(h4 & 0xFF),
            UInt8((h5 >> 24) & 0xFF), UInt8((h5 >> 16) & 0xFF), UInt8((h5 >> 8) & 0xFF), UInt8(h5 & 0xFF),
            UInt8((h6 >> 24) & 0xFF), UInt8((h6 >> 16) & 0xFF), UInt8((h6 >> 8) & 0xFF), UInt8(h6 & 0xFF),
            UInt8((h7 >> 24) & 0xFF), UInt8((h7 >> 16) & 0xFF), UInt8((h7 >> 8) & 0xFF), UInt8(h7 & 0xFF)]
    }

    /**
     * 获取哈希值的字节缓冲区
     *
     * @return 返回32字节的哈希值缓冲区
     */
    public func arrayBuffer(): Array<Byte> {
        finalize()
        let buffer = Array<Byte>(32, {i => 0})
        var offset = 0

        // Convert Int64 to bytes
        for (value in [h0, h1, h2, h3, h4, h5, h6, h7]) {
            buffer[offset] = UInt8((value >> 24) & 0xFF)
            buffer[offset + 1] = UInt8((value >> 16) & 0xFF)
            buffer[offset + 2] = UInt8((value >> 8) & 0xFF)
            buffer[offset + 3] = UInt8(value & 0xFF)
            offset += 4
        }

        return buffer
    }

    /**
     * 获取哈希值的字节数组
     *
     * @return 返回32字节的哈希值数组
     */
    public func array(): Array<Byte> {
        return digest()
    }

    /**
     * 获取十六进制格式的哈希值字符串
     *
     * @return 返回64字符的十六进制哈希字符串
     */
    public func toString(): String {
        return hex()
    }

}
