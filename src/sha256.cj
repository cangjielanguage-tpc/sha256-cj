package hello_world
import std.format.Formatter
import std.unicode.*

public class SHA256 {
    var repeat_num = 1

    // groups

    var msg_binary: String = ""

    var str2: StringBuilder = StringBuilder()

    var H0: String = "6a09e667"

    var H1: String = "bb67ae85"

    var H2: String = "3c6ef372"

    var H3: String = "a54ff53a"

    var H4: String = "510e527f"

    var H5: String = "9b05688c"

    var H6: String = "1f83d9ab"

    var H7: String = "5be0cd19"

    var A: String = "";

    var B: String = "";

    var C: String = "";

    var D: String = "";

    var E: String = "";

    var F: String = "";

    var G: String = "";

    var H: String = "";

    var output: String = ""

    var begin: Int64 = 0

    var end: Int64 = 0

    var k: Array<String> = Array<String>(64) { _ => "" }

    var K: Array<String> = ["428a2f98", "71374491", "b5c0fbcf", "e9b5dba5", "3956c25b", "59f111f1", "923f82a4", "ab1c5ed5", "d807aa98", "12835b01", "243185be", "550c7dc3", "72be5d74", "80deb1fe", "9bdc06a7", "c19bf174", "e49b69c1", "efbe4786", "0fc19dc6", "240ca1cc", "2de92c6f", "4a7484aa", "5cb0a9dc", "76f988da", "983e5152", "a831c66d", "b00327c8", "bf597fc7", "c6e00bf3", "d5a79147", "06ca6351", "14292967", "27b70a85", "2e1b2138", "4d2c6dfc", "53380d13", "650a7354", "766a0abb", "81c2c92e", "92722c85", "a2bfe8a1", "a81a664b", "c24b8b70", "c76c51a3", "d192e819", "d6990624", "f40e3585", "106aa070", "19a4c116", "1e376c08", "2748774c", "34b0bcb5", "391c0cb3", "4ed8aa4a", "5b9cca4f", "682e6ff3", "748f82ee", "78a5636f", "84c87814", "8cc70208", "90befffa", "a4506ceb", "bef9a3f7", "c67178f2"]

    var w: Array<String> = Array<String>(80) { _ => "" }

    public init(msg: String) {
        for (i in 0..64) {
            k[i] = hexToBi(K[i])
        }

        msg_binary = stringToBinary(msg)
        let LENGTH = msg_binary.size
        if (LENGTH < 448) {
            repeat_num = 1
        } else {
            if (LENGTH >= 448 && LENGTH <= 512) {
                repeat_num = 2
            } else {
                if (LENGTH % 512 < 448) {
                    repeat_num = LENGTH / 5122 + 1
                } else {
                    repeat_num = LENGTH / 512 + 2
                }
            }
        }

        
        let cw = Array<Rune>(512 * repeat_num) { _ => r'0' }
        for (i in 0..LENGTH) {
            // placing bits
            cw[i] = Rune(msg_binary[i])
        }

        let str1 = LENGTH.format("b")
        if (LENGTH < 448) {
            cw[LENGTH] = r'1'
            for (i in LENGTH + 1..512 * repeat_num - str1.size) {
                cw[i] = r'0'
            }
            for (i in 512 * repeat_num - str1.size..512 * repeat_num) {
                cw[i] = Rune(str1[Int64(i - 512 * repeat_num + str1.size)])
            }
        }
        if (LENGTH >= 448 && LENGTH <= 512) {
            cw[LENGTH] = r'1'
            for (i in LENGTH + 1..512 * repeat_num - str1.size) {
                cw[i] = r'0'
            }
            for (i in 512 * repeat_num - str1.size..512 * repeat_num) {
                cw[i] = Rune(str1[Int64(i - 512 * repeat_num + str1.size)])
            }
        }
        if (LENGTH > 512) {
            cw[LENGTH] = r'1'
            for (i in LENGTH + 1..512 * repeat_num - str1.size) {
                cw[i] = r'0'
            }
            for (i in 512 * repeat_num - str1.size..512 * repeat_num) {
                cw[i] = Rune(str1[Int64(i - 512 * repeat_num + str1.size)])
            }
        }

 
        let str2 = Array<Rune>(512 * repeat_num) { _ => r'0' }

        for (i in 0..512 * repeat_num) {
            str2[i] = cw[i]
        }

        for (n in 0..repeat_num) {
            // w[0] to w[80]
            var str3: String = String()
            let temp = StringBuilder()
            for (i in n * 512..(n + 1) * 512) {
                temp.append(str2[i])
            }
            str3 = temp.toString()

            for (i in 0..16) {
                w[i] = str3[i * 32..(i + 1) * 32]
            }

            for (i in 16..64) {
                w[i] = Add(Add(smallSigmaOne(w[i - 2]), w[i - 7]), Add(smallSigmaZero(w[i - 15]), w[i - 16]))
            }

            A = hexToBi(H0)
            B = hexToBi(H1)
            C = hexToBi(H2)
            D = hexToBi(H3)
            E = hexToBi(H4)
            F = hexToBi(H5)
            G = hexToBi(H6)
            H = hexToBi(H7)
            SHA_256(A, B, C, D, E, F, G, H)
        }
    }

    func getHash(): String {
        output = H0+H1+H2+H3+H4+H5+H6+H7;
        // debug
        return output.toUpper()
    }

    // Calculating A,B,C,D,E,F,G,H

    func stringToBinary(str: String): String {
        var str2: StringBuilder = StringBuilder()
        for (i in 0..Int32(str.size)) {
            str2.append(fillZero(Int32(UInt32(Rune(str[Int64(i)]))).format("b"), 8))
        }
        return str2.toString()
    }

    func fillZero(str: String, n: Int64): String {
        var str2: String = String()
        let str1 = StringBuilder()
        if (str.size < n) {
            for (i in 0..n - str.size) {
                str1.append('0')
                str2 = str1.toString()
            }
        }
        return str2 + str 
    }


    // different OR

    func bit_df_or(str1: String, str2: String): String {
        var str: String = String()
        let s = StringBuilder()
        for (i in 0..str1.size) {
            if (Rune(str1[Int64(i)]) == Rune(str2[Int64(i)])) {
                s.append('0')
                str = s.toString()
            } else {
                s.append('1')
                str = s.toString()
            }
        }
        return str
    }

    // same OR

    func bit_sa_or(str1: String, str2: String): String {
        var str: String = String()
        let s = StringBuilder()
        for (i in 0..str1.size) {
            if (Rune(str1[Int64(i)]) == Rune(str2[Int64(i)])) {
                s.append('1')
                str = s.toString()
            } else {
                s.append('0')
                str = s.toString()
            }
        }
        return str
    }

    // AND

    func and(str1: String, str2: String): String {
        var str: String = String()
        let s = StringBuilder()
        for (i in 0..str1.size) {
            if (Rune(str1[Int64(i)]) == r'0' || Rune(str2[Int64(i)]) == r'0') {
                s.append('0')
                str = s.toString()
            } else {
                s.append('1')
                str = s.toString()
            }
        }
        return str
    }

    // OR

     func bit_or(str1: String, str2: String): String {
        var str: String = String()
        let s = StringBuilder()
        for (i in 0..str1.size) {
            if (Rune(str1[Int64(i)]) == r'1' || Rune(str2[Int64(i)]) == r'1') {
                s.append('1')
                str = s.toString()
            } else {
                s.append('0')
                str = s.toString()
            }
        }
        return str
    }


    // NOT

    func not(str1: String): String {
        var str: String = String()
        let s = StringBuilder()
        for (i in 0..str1.size) {
            if (Rune(str1[Int64(i)]) == r'0') {
                s.append('1')
                str = s.toString()
            } else {
                s.append('0')
                str = s.toString()
            }
        }
        return str
    }

     func SHA_256(A: String, B: String, C: String, D: String, E: String, F: String, G: String, H: String): Unit {
        var j2cj_param_generated_H = H
        var j2cj_param_generated_G = G
        var j2cj_param_generated_F = F
        var j2cj_param_generated_E = E
        var j2cj_param_generated_D = D
        var j2cj_param_generated_C = C
        var j2cj_param_generated_B = B
        var j2cj_param_generated_A = A
        var temp1: String = String()
        var temp2: String = String()
        for (i in 0..64) {
            temp1 = T1(j2cj_param_generated_H, j2cj_param_generated_E, ch(j2cj_param_generated_E, j2cj_param_generated_F, j2cj_param_generated_G), w[i], k[i])
            temp2 = Add(temp1, T2(j2cj_param_generated_A, maj(j2cj_param_generated_A, j2cj_param_generated_B, j2cj_param_generated_C)))

            j2cj_param_generated_H = j2cj_param_generated_G
            j2cj_param_generated_G = j2cj_param_generated_F
            j2cj_param_generated_F = j2cj_param_generated_E
            j2cj_param_generated_E = Add(j2cj_param_generated_D, temp1)
            j2cj_param_generated_D = j2cj_param_generated_C
            j2cj_param_generated_C = j2cj_param_generated_B
            j2cj_param_generated_B = j2cj_param_generated_A
            j2cj_param_generated_A = temp2
        }
        H0 = biToHex(Add(j2cj_param_generated_A, hexToBi(H0)))
        H1 = biToHex(Add(j2cj_param_generated_B, hexToBi(H1)))
        H2 = biToHex(Add(j2cj_param_generated_C, hexToBi(H2)))
        H3 = biToHex(Add(j2cj_param_generated_D, hexToBi(H3)))
        H4 = biToHex(Add(j2cj_param_generated_E, hexToBi(H4)))
        H5 = biToHex(Add(j2cj_param_generated_F, hexToBi(H5)))
        H6 = biToHex(Add(j2cj_param_generated_G, hexToBi(H6)))
        H7 = biToHex(Add(j2cj_param_generated_H, hexToBi(H7)))
    }

    // rotate left n bits

     func rotl(str: String, n: Int32): String {
        return str[0..Int64(n)] + str[Int64(n)..]
    }


    // rotate right n bits

     func rotr(str: String, n: Int32): String {
        return str[Int64(Int32(str.size) - n)..] + str[0..Int64(Int32(str.size) - n)]
    }

    // right shift n bits

     func shr(str: String, n: Int32): String {
        let fillZero = Array<Rune>(Int64(n)) { _ => r'\u{0000}' }
        for (i in 0..fillZero.size) {
            fillZero[i] = r'0'
        }
        let str1: String = str[0..Int64(Int32(str.size) - n)]
        let temp = StringBuilder()
        for (i in 0..fillZero.size) {
            temp.append(fillZero[i])
        }
        return temp.toString() + str1
    }

    // ADD

     func Add(str1: String, str2: String): String {
        let cArray = Array<Rune>(32) { _ => r'\u{0000}' }
        var flag : UInt32= 0
        let a : Rune = '0'
        for (i in str1.size - 1..=0:-1) {

            cArray[i]= Rune(((UInt32(Rune(str1[i])) - UInt32(a) + UInt32(Rune(str2[i])) - UInt32(a) + flag) % 2) + UInt32(a))
            if(((UInt32(Rune(str1[i])) - UInt32(a))+(UInt32(Rune(str2[i])) - UInt32(a)) + flag)>=2) {
                flag = 1
            } else {
                flag = 0
            }
        }
        let temp = StringBuilder()
        for (i in 0..cArray.size) {
            temp.append(cArray[i])
        }
        return temp.toString()
    }


     func ch(str1: String, str2: String, str3: String): String {
        return bit_df_or(and(str1, str2), and(not(str1), str3))
    }

     func maj(str1: String, str2: String, str3: String): String {
        return bit_df_or(bit_df_or(and(str1, str2), and(str1, str3)), and(str2, str3))
    }

     func smallSigmaZero(str1: String): String {
        return bit_df_or(bit_df_or(rotr(str1, 7), rotr(str1, 18)), shr(str1, 3))
    }

     func smallSigmaOne(str1: String): String {
        return bit_df_or(bit_df_or(rotr(str1, 17), rotr(str1, 19)), shr(str1, 10))

    }

     func bigSigmaZero(str1: String): String {
        return bit_df_or(bit_df_or(rotr(str1, 2), rotr(str1, 13)), rotr(str1, 22))
    }

     func bigSigmaOne(str1: String): String {
        return bit_df_or(bit_df_or(rotr(str1, 6), rotr(str1, 11)), rotr(str1, 25))
    }

     func biToHex(str: String): String {
        var st: StringBuilder = StringBuilder()
        var temp : String = ""
        for (i in 0..str.size / 4) {
            let temp_str =  str[Int64(i * 4)..Int64((i + 1) * 4)]
            match (temp_str) {
                case "0000" => temp = "0"
                case "0001" => temp = "1"
                case "0010" => temp = "2"
                case "0011" => temp = "3"
                case "0100" => temp = "4"
                case "0101" => temp = "5"
                case "0110" => temp = "6"
                case "0111" => temp = "7"
                case "1000" => temp = "8"
                case "1001" => temp = "9"
                case "1010" => temp = "a"
                case "1011" => temp = "b"
                case "1100" => temp = "c"
                case "1101" => temp = "d"
                case "1110" => temp = "e"
                case "1111" => temp = "f"
                case _ => ()
            }
            st.append(temp)
        }
        return st.toString()
    }


    func hexToBi(str: String): String {
        var temp: String = ""
        var st: String = ""
        for (i in 0..Int32(str.size)) {
            match (Rune(str[Int64(i)])) {
                case r'0' => st = "0000"
                case r'1' => st = "0001"
                case r'2' => st = "0010"
                case r'3' => st = "0011"
                case r'4' => st = "0100"
                case r'5' => st = "0101"
                case r'6' => st = "0110"
                case r'7' => st = "0111"
                case r'8' => st = "1000"
                case r'9' => st = "1001"
                case r'a' => st = "1010"
                case r'b' => st = "1011"
                case r'c' => st = "1100"
                case r'd' => st = "1101"
                case r'e' => st = "1110"
                case r'f' => st = "1111"
                case _ => ()
            }
            temp = temp + st
        }
        return temp
    }

    // find T1

    func T1(str_h: String, str_e: String, str_ch: String, str_w: String, str_k: String): String {

        return Add(Add(Add(str_h, bigSigmaOne(str_e)), Add(str_ch, str_w)), str_k)
    }

    // find T2

    func T2(str_a: String, str_maj: String): String {
        return Add(bigSigmaZero(str_a), str_maj)
    }

}