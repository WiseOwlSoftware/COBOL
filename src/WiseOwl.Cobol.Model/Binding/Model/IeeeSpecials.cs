// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The one place the ISO/IEC 60559:2020 Clause 3 canonical encodings are written down, and the
/// implementing site of the Annex A.1 item 176 determination published in <c>docs/conformance</c> §7 under
/// <c>DOC-A.1-176</c>. ISO §2023:14.9.39.4 GR34/GR35 leave the NaN payload to the implementor and
/// A.1 item 176 makes documenting the choice mandatory, so the values below are a published conformance claim,
/// not an incidental encoding, which is why they live in one testable function rather than inline in the
/// emitter, and why <c>IeeeSpecialsTests</c> asserts what each one decodes to.
/// <para>The receiver of a Format-15 float word is confined by §2023:14.9.39.3 SR32 to a STANDARD floating-point
/// usage; of those, the two Wise Owl COBOL provides map exactly onto the CLR's IEEE types (FLOAT-BINARY-32 →
/// <c>float</c> = binary32, FLOAT-BINARY-64 → <c>double</c> = binary64) so the interchange format GR33-GR35
/// name is the carrier and nothing is approximated here. FLOAT-BINARY-128 and the two FLOAT-DECIMAL usages are
/// Annex A.3 items 17/19 documented non-support, refused at declaration (COBOL1564), so no receiver of those
/// usages reaches this code.</para>
/// <para>every value is spelled as a bit pattern, never as a CLR constant or a negation. <c>double.NaN</c> is
/// 0xFFF8000000000000 (its sign bit is set) so GR34's "otherwise the sign is positive" would have to be
/// written <c>-double.NaN</c> and would then depend on how a constant negation folds; and the CLR has no
/// signaling-NaN constant at all, because every managed arithmetic path quiets one.</para>
/// <para>and a bit pattern is not enough on its own. An inline
/// <c>BitConverter.Int32BitsToSingle(unchecked((int)0x7F800001))</c> rests on the premise that "a reinterpretation
/// performs no arithmetic, and so cannot quiet the value". The expression cannot; the pipeline can, twice: the
/// JIT folds an inline reinterpretation of a constant into a floating constant, which it carries as a
/// <c>double</c> (the binary32 SNaN comes out <c>0x7FC00001</c> in an optimized build), and a binary32 image
/// lane would widen the value through <c>double</c> on its way to the item's bytes. The value reaches the item
/// through <c>CobolFloat.FromBinary32Bits</c> (opaque to the JIT) and <c>NumericImage.FormatImageSingle</c> (no
/// binary64), and <c>IeeeSpecialsTests</c> asserts the stored image, not the expression.</para></summary>
internal static class IeeeSpecials
{
    /// <summary>The table: the interchange-format bits of <paramref name="which"/> for the receiver's carrier,
    /// and the only place they are written (binary32 in the low 32 bits). The emitter spells them through
    /// <c>CobolFloat.FromBinary32Bits</c> / <c>FromBinary64Bits</c>, an opaque runtime call, never an inline constant (see
    /// <c>CobolFloat.FromBinary32Bits</c> for why a JIT constant quiets the binary32 signaling NaN), so the
    /// emitted value is these bits by construction, and a test decodes them (is it a NaN? is the quiet bit where
    /// GR34/GR35 require? is the sign GR3x's?) instead of string-matching emitted text.
    /// <para>ISO/IEC 60559:2020 Clause 3: a NaN has the biased exponent all ones and a nonzero significand; the
    /// leading significand bit distinguishes them, set is quiet, clear is signaling (and a signaling NaN needs
    /// some other significand bit nonzero, so the payload is the minimal 1).</para>
    /// <code>
    ///   binary32  quiet +  0x7FC00000           signaling +  0x7F800001
    ///   binary64  quiet +  0x7FF8000000000000   signaling +  0x7FF0000000000001
    /// </code>
    /// <para>The payload is A.1 item 176's implementor-defined value: zero for the quiet form (the canonical NaN
    /// every IEEE implementation produces) and one for the signaling form (the smallest payload that keeps the
    /// significand nonzero). Both are published in docs/conformance/7, DOC-A.1-176.</para></summary>
    /// <param name="which">The special value of the SET statement or the VALUE clause.</param>
    /// <param name="single">True for binary32 (<c>float</c>, USAGE FLOAT-BINARY-32), false for binary64.</param>
    /// <param name="negative">GR33/GR34/GR35's own last sentence: the SIGN phrase's sign, positive when the
    /// phrase is absent.</param>
    internal static ulong Bits(IeeeSpecial which, bool single, bool negative)
    {
        ulong signBit = negative ? (single ? 0x8000_0000UL : 0x8000_0000_0000_0000UL) : 0UL;
        ulong magnitude = which switch
        {
            IeeeSpecial.Infinity => single ? 0x7F80_0000UL : 0x7FF0_0000_0000_0000UL,
            IeeeSpecial.QuietNaN => single ? 0x7FC0_0000UL : 0x7FF8_0000_0000_0000UL,
            _ => single ? 0x7F80_0001UL : 0x7FF0_0000_0000_0001UL,
        };
        return signBit | magnitude;
    }
}
