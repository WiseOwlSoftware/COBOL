// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>Which of an arithmetic statement's items the COBOL-85 composite of operands superimposes
/// (§1985:VI.6.4.4 SR2: "the superimposition of specified operands in a statement"; each statement names its
/// own). ADD and SUBTRACT use every operand (§1985:VI.6.6.3 SR3 a, §1985:VI.6.26.3 SR3 a; format 2 less the items
/// after GIVING, which the caller leaves out of the receivers), MULTIPLY and DIVIDE the RECEIVING items only
/// (§1985:VI.6.20.3 SR3; DIVIDE except the REMAINDER item, §1985:VI.6.11.3 SR3). From COBOL-2002 on the compiler counts
/// every operand whatever this says (the 2023 text: §2023:14.9.26.3 SR4, "determined by using all of the operands").</summary>
internal enum CompositeMembers
{
    /// <summary>Every operand and every receiver of the statement.</summary>
    AllOperands,

    /// <summary>The receiving data items alone at COBOL-85.</summary>
    ReceivingItems85,
}

/// <summary>The size rule of the composite of operands (§2023:14.7.7) of ADD, SUBTRACT, MULTIPLY and DIVIDE.</summary>
internal sealed class ArithmeticCompositeRule(DataBinder data)
{
    /// <summary>The per-edition COMPOSITE-OF-OPERANDS check (ISO §2023:14.7.7 SR2, NATIVE arithmetic, the four
    /// arithmetic statements ONLY — COMPUTE expressions are explicitly exempt, §2023:8.8.1.2 GR7): the hypothetical item
    /// superimposing the statement's fixed-point operands aligned on their decimal points shall not exceed the
    /// edition's digit cap (18 at COBOL-85, §1985:VI.6.4.4 SR2; 31 from 2002). Float/binary-native operands are excluded
    /// (rule 2b — the composite is then over the remaining operands).</summary>
    public bool CheckComposite(string verb, IEnumerable<BoundExpr> operands, IEnumerable<Receiver> receivers,
        CompositeMembers members = CompositeMembers.AllOperands)
    {
        if (data.Procedure.InForce(data.State.Configuration.Options).Arithmetic != ArithmeticMode.Native) return true;   // §2023:14.7.7 SR2 applies only where native arithmetic is in force for the statement (§2002:8.8.1.3)
        int maxInt = 0, maxFrac = 0;
        bool leftOut = false;   // rule 2 b)'s premise: an operand of a kind it leaves out of the composite is written
        void Shape(int digits, int scale)
        {
            maxInt = Math.Max(maxInt, digits - scale);   // a negative (P-scaled) scale ADDS integer positions
            maxFrac = Math.Max(maxFrac, Math.Max(0, scale));
        }
        // ISO §2023:14.7.7 rule 2b: a data item of usage binary-char/-short/-long/-double is EXCLUDED from the composite
        // (the composite is then over the OTHER operands, still capped at 31) — like a floating-point operand. Those
        // four picture-less usages carry Category Numeric + IsFloat false, so without this guard they were wrongly
        // superimposed (BINARY-DOUBLE contributes up to 20 integer digits) and pushed a conforming program past 31
        // (COBOL0805). COMP-5 is NOT in rule 2b's list and stays counted; float usages are already IsFloat. (CA6.)
        // Category NUMERIC-EDITED is IN the composite: a MULTIPLY/DIVIDE GIVING resultant is a
        // composite member (§2023:14.9.26.3 SR4 counts ALL operands; §2023:14.9.12.3 SR4 excludes only REMAINDER) and
        // §2023:14.9.26.3/§2023:14.9.12.3 SR2 admit it as numeric-edited — requiring Category Numeric silently dropped it.
        // A floating-point-FORM edited mask (IsFloatEdited) is excluded as a DOCUMENTED READING, not rule 2b's
        // text (its list names usages and float literals, never an edited form): the composite is a
        // superimposition "aligned on their decimal points" (§2023:14.7.7 SR2's own definition) and an E-form mask
        // has no fixed decimal point to align — the same property that puts every listed exclusion outside
        // the superimposition. Its DigitPositions is 0 anyway, so inclusion would contribute nothing.
        static bool InComposite(PicInfo p) =>
            p is { Category: PicCategory.Numeric or PicCategory.NumericEdited, IsFloat: false, IsFloatEdited: false }
            && !UsageFamilies.IsFixedWidthBinary(p.Usage);
        static bool LeftOutByUsage(PicInfo p) => p.IsFloat || UsageFamilies.IsFixedWidthBinary(p.Usage);
        void OfExpr(BoundExpr e)
        {
            switch (e)
            {
                case BoundIntrinsicCall: leftOut = true; break;
                case BoundNumRef { Place.Item.Pic: { } p } when InComposite(p):
                    var (d, s) = ValueLiteralScreen.StoredShapeOf(p);   // the ONE fixed-point geometry (edited: mask-derived)
                    Shape(d, s);
                    break;
                case BoundNumRef { Place.Item.Pic: { } p } when LeftOutByUsage(p): leftOut = true; break;
                // §2023:14.7.7 rule 2a/2b: a FLOATING-POINT literal is excluded from the composite — counting the
                // E-form's characters here rejected legal `ADD 1.5E+3 TO <PIC 9(28)>`. The exclusion is
                // COBOL-2014's (§2014:14.7.6 rule 2, a floating-point literal among the operands rule 2b leaves out; the
                // 2014 Annex lists it as the change from the previous standard): §2002:14.6.6 SR2 excludes only intrinsic
                // functions and the binary and floating-point usages, so at COBOL-2002 a floating-point literal counts.
                // ⛔ AT ITS VALUE'S POSITIONS: the operands are superimposed "aligned on their decimal points", and the literal's value is
                // its significand times the power of ten (§2002:8.3.1.2.2.2 rule 5), so the exponent moves the point: 1.0E-100 has
                // 101 fraction positions, and a 31-digit significand times 10 ** 30 is a 31-digit integer.
                case BoundNumLiteral lit when !data.Edition.Edition.CompositeLeavesOutFloatingLiterals
                                              || !WiseOwl.Cobol.Frontend.Common.NumericLiteral.IsFloatingPointForm(lit.Text):
                    // The significand's written digits, and their scale moved by the exponent, from the one numeric-literal split.
                    // A bound numeric literal's text is canonical (ExpressionBinder.CheckLiteral, the folds' FormatFunctionText),
                    // so one that does not split is a binder defect, reported here rather than left out of the composite.
                    if (!WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryParse(lit.Text, out var parts))
                        throw new InvalidOperationException($"bound numeric literal '{lit.Text}' is not a canonical numeric literal");
                    int exponent = 0;
                    if (parts.IsFloating && !parts.TryExponent(out exponent)) break;   // a literal its own form rule refused
                    Shape(parts.Digits.Length, parts.Scale - exponent);
                    break;
                case BoundNumLiteral: leftOut = true; break;   // a floating-point literal, from COBOL-2014
            }
        }
        bool receiversOnly = members is CompositeMembers.ReceivingItems85 && data.Edition.Edition.CompositeOfProductIsOfReceivers;
        if (!receiversOnly) foreach (var e in operands) OfExpr(e);
        foreach (var r in receivers)
            if (r.Place.Item.Pic is { } rp)
            {
                if (LeftOutByUsage(rp)) leftOut = true;
                if (!InComposite(rp)) continue;
                var (rd, rs) = ValueLiteralScreen.StoredShapeOf(rp);
                Shape(rd, rs);
            }

        // The cap is the edition's digit capacity: 31 from COBOL-2002 (§2023:14.7.7 SR2a) and 18 at COBOL-85
        // (§1985:VI.6.4.4 SR2: "must not contain more than 18 decimal digits"). The earlier "31 at every edition"
        // rested on CCVS-85 NC101A (MULTIPLY 9(3)V9(3) BY 9(18)), but at 85 that composite is its one receiver, 18
        // digits (§1985:VI.6.20.3 SR3), so the program conforms to the 18-digit cap.
        int composite = maxInt + maxFrac;
        int cap = data.Edition.MaxDigits;
        if (composite <= cap) return true;
        data.Edition.Error(DiagnosticCatalog.ArithmeticCompositeTooWide,
            $"{verb}: the composite of operands spans {composite} digits ({maxInt} integer + {maxFrac} fraction); "
            + (leftOut
                ? data.Edition.Edition.Cite(
                    "ISO/IEC 1989:1985 caps the composite of operands at 18 digits (§1985:VI.6.4.4 SR2)",
                    "where an operand is an intrinsic function, a floating-point literal or an item of a binary or floating-point "
                    + "usage, ISO/IEC 1989 caps the composite of all other operands at 31 digits (§2023:14.7.7 rule 2 b))",
                    "where an operand is an intrinsic function or an item of a binary or floating-point usage, ISO/IEC 1989 caps "
                    + "the composite of the other operands at 31 digits (§2002:14.6.6 rule 2 b))",
                    "where an operand is an intrinsic function, a floating-point literal or an item of a binary or floating-point "
                    + "usage, ISO/IEC 1989 caps the composite of all other operands at 31 digits (§2014:14.7.6 rule 2 b))")
                : data.Edition.Edition.Cite(
                    "ISO/IEC 1989:1985 caps the composite of operands at 18 digits (§1985:VI.6.4.4 SR2)",
                    "ISO/IEC 1989 caps the composite of operands at 31 digits (§2023:14.7.7 rule 2 a))",
                    "ISO/IEC 1989 caps the composite of operands at 31 digits (§2002:14.6.6 rule 2 a))",
                    "ISO/IEC 1989 caps the composite of operands at 31 digits (§2014:14.7.6 rule 2 a))")));
        return false;
    }
}
