import Toybox.Lang;

// 32-bit hash and mulberry32, as in the simulator (DESIGN.md, Appendix B.1). Monkey C's
// Number is a signed 32-bit int; products go through Long and are truncated to the
// low 32 bits, which is what Math.imul and `n|0` do in the simulator (DESIGN.md §15.3).
module Rand {

    // The low 32 bits of n, as a signed Number.
    function trunc32(n as Long) as Number {
        var v = n & 0xFFFFFFFFl;
        if (v >= 0x80000000l) {
            v -= 0x100000000l;
        }
        return v.toNumber();
    }

    function imul(a as Number, b as Number) as Number {
        return trunc32(a.toLong() * b.toLong());
    }

    // x >>> n for 0 < n < 32: an arithmetic shift with the sign bits masked off.
    function ushr(x as Number, n as Number) as Number {
        return (x >> n) & ((1 << (32 - n)) - 1);
    }

    // Unsigned 32-bit result, as a Long.
    function hash(n as Long) as Long {
        var x = trunc32(n);
        x = imul(x ^ ushr(x, 16), 0x45d9f3b);
        x = imul(x ^ ushr(x, 16), 0x45d9f3b);
        return (x ^ ushr(x, 16)).toLong() & 0xFFFFFFFFl;
    }

    function hashMod(n as Long, m as Number) as Number {
        return (hash(n) % m.toLong()).toNumber();
    }

}

// mulberry32 in Longs with nothing called: a first update draws some 360 numbers, and through
// Rand's helpers they took about half of the instructions the Forerunner 255 allows a call (#69).
class Mulberry {

    private var _a as Long;     // the state, the low 32 bits, unsigned

    function initialize(seed as Long) {
        _a = seed & 0xFFFFFFFFl;
    }

    // In [0, 1). Every value is kept unsigned, so >> is >>>. One factor of each product is made
    // signed, which leaves its low 32 bits as they are and keeps the product inside a Long.
    function next() as Float {
        var a = (_a + 0x6D2B79F5l) & 0xFFFFFFFFl;
        _a = a;
        var f = a | 1l;
        if (f >= 0x80000000l) {
            f -= 0x100000000l;
        }
        var t = ((a ^ (a >> 15)) * f) & 0xFFFFFFFFl;
        f = t | 61l;
        if (f >= 0x80000000l) {
            f -= 0x100000000l;
        }
        t = ((t + (t ^ (t >> 7)) * f) & 0xFFFFFFFFl) ^ t;
        var r = ((t ^ (t >> 14)).toDouble() / 4294967296.0d).toFloat();
        return r < 1.0 ? r : 0.99999994;
    }

}
