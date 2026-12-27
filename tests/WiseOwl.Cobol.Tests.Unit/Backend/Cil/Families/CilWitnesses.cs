// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// THE WITNESSES OF THE CIL BACK ENDS (kb/Work PB6834 P6, PB6939): the lead's probes, and one program per shape of the Converted families the
/// IL emitter emits (<see cref="Admitted"/>). Each expected output is COMPUTED FROM THE RULE ITS
/// <see cref="CilWitnessProgram.Rule"/> cites, worked in the comment above it, never copied from a run; every citation
/// was checked with <c>scripts/spec/cite.py --check</c>.
/// <para>The decimal device form of a numeric item is the implementor-defined conversion of §2023:14.9.11.4 GR1, as
/// docs/conformance/7/DOC-A.1-56.md states it for the default <c>--numeric-display decimal</c>: the PICTURE's digit
/// positions zero-padded, an unsigned item with no sign, a signed item with a leading <c>+</c> or <c>-</c> (<c>+</c> for
/// zero).</para>
/// </summary>
internal static class CilWitnesses
{
    /// <summary>A fixed-form program from <paramref name="body"/>: each line is moved to column 8 (area A), so a line the
    /// body indents four places is in area B.</summary>
    public static string Fixed(string body) =>
        string.Join("\n", body.Replace("\r\n", "\n").Split('\n').Select(line => line.Length == 0 ? "" : "       " + line)) + "\n";

    // ── The lead's probes (E:\COBOL-coord\scratch\w20262349-PB6834\src), verbatim ───────────────────────────────────────

    /// <summary>cil2: P1 displays three literals as one line (§2023:14.9.11.4 GR1, GR6, GR10): <c>HELLO WORLD</c>. MOVE 5
    /// TO A makes A +5, and MOVE A TO B, B unsigned, gives B the absolute value 5 (§2023:14.9.25.4 GR6). P2 is reached by
    /// fall-through (§2023:14.6.3). ADD A 3 TO B: the initial evaluation is 5 + 3 = 8, and B becomes 5 + 8 = 13
    /// (§2023:14.9.2.4 GR1). ADD 1 TO A B: A becomes 6, B 14. DISPLAY B A: B's 18 digit positions, then A as a signed
    /// four-digit item: <c>000000000000000014+0006</c>; DISPLAY A: <c>+0006</c>. GOBACK in the main program operates as STOP
    /// RUN (§2023:14.9.18.4 GR3), a normal termination (§2023:14.9.42.4 GR4): exit status 0.</summary>
    public static readonly CilWitnessProgram Cil2 = new("cil2", 2023, """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. CIL2.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC S9(4) VALUE -12.
               77 B PIC 9(18) VALUE 30.
               01 C PIC 9(20).
               PROCEDURE DIVISION.
               P1.
                   DISPLAY "HELLO" " " "WORLD".
                   MOVE 5 TO A.
                   MOVE A TO B.
               P2.
                   ADD A 3 TO B.
                   ADD 1 TO A B.
                   DISPLAY B A.
                   DISPLAY A.
                   GOBACK.

        """, "§2023:14.9.11.4 GR1, §2023:14.9.25.4 GR6, §2023:14.9.2.4 GR1, §2023:14.9.18.4 GR3",
        "HELLO WORLD\n000000000000000014+0006\n+0006\n");

    /// <summary>cil3: ADD 5 TO N forms 1003, further from zero than N's three digits permit: EC-SIZE-TRUNCATION
    /// (§2023:14.7.5), fatal, with checking not enabled, so the implementor defines the disposition (§2023:14.6.13.1.3 GR8):
    /// docs/conformance/7/DOC-A.1-70.md, execution continues and N receives the low-order digits, 003. DISPLAY of seven
    /// operands, one transfer: <c>N=003 W=-12345678901234567890 x y</c>. DISPLAY ... WITH NO ADVANCING leaves the device
    /// on the line (§2023:14.9.11.4 GR9), so the next DISPLAY continues it: <c>NOADV!</c>. MOVE W TO N: the absolute
    /// value (§2023:14.9.25.4 GR6) truncated to N's three low-order digits (§2023:14.6.8.2): 890. STOP RUN ends the run
    /// unit (§2023:14.9.42.4 GR6) before P2, a normal termination (GR4).</summary>
    public static readonly CilWitnessProgram Cil3 = new("cil3", 2023, """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. CIL3.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 N PIC 9(3) VALUE 998.
               01 W PIC S9(20) VALUE -12345678901234567890.
               PROCEDURE DIVISION.
               P1.
                   ADD 5 TO N.
                   DISPLAY "N=" N " W=" W " " "x" " " "y".
                   DISPLAY "NOADV" WITH NO ADVANCING.
                   DISPLAY "!".
                   MOVE W TO N.
                   DISPLAY N.
                   STOP RUN.
               P2.
                   DISPLAY "NOT REACHED".

        """, "§2023:14.7.5, §2023:14.6.13.1.3 GR8 (DOC-A.1-70), §2023:14.9.11.4 GR9, §2023:14.6.8.2, §2023:14.9.42.4 GR6",
        "N=003 W=-12345678901234567890 x y\nNOADV!\n890\n");

    private const string Cil5Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. CIL5.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               77 N PIC S9(3) VALUE -7.
               PROCEDURE DIVISION.
               P1.
                   MOVE 123456 TO N.
                   DISPLAY "N=" N.
               P2.
                   DISPLAY "END".

        """;

    /// <summary>cil5: MOVE 123456 TO N keeps the three low-order digits (§2023:14.6.8.2) with the positive sign of the
    /// literal (§2023:14.9.25.4 GR6): <c>N=+456</c>. P1 falls through to P2 (§2023:14.6.3): <c>END</c>. Past the last
    /// statement an implicit GOBACK is executed (§2023:14.6.3), which in a main program operates as STOP RUN: exit 0.</summary>
    public static readonly CilWitnessProgram Cil5 = new("cil5", 2023, Cil5Source,
        "§2023:14.6.8.2, §2023:14.9.25.4 GR6, §2023:14.6.3", "N=+456\nEND\n");

    /// <summary>cil5 under COBOL-85: the same output; DOC-A.1-56's decimal form is the default at every <c>--std</c>.</summary>
    public static readonly CilWitnessProgram Cil5At85 = Cil5 with { Name = "cil5x85", Edition = 85 };

    /// <summary>cil5 under COBOL 2002: the same output, for the same reason.</summary>
    public static readonly CilWitnessProgram Cil5At2002 = Cil5 with { Name = "cil5x02", Edition = 2002 };

    // ── DISPLAY ─────────────────────────────────────────────────────────────────

    /// <summary>The operand-count arms (one operand; two to four, one <c>string.Concat</c>; five and more, the array form)
    /// and each numeric device form. One operand: <c>ONE</c>. Four: <c>abcd</c>. Six: <c>123456</c> (§2023:14.9.11.4 GR6:
    /// the operands' values transferred in sequence). U PIC 9(5) holding 42: <c>00042</c>; S PIC S9(3) holding -5:
    /// <c>-005</c>; Z PIC S9(2) holding 0: <c>+00</c> (DOC-A.1-56 (c): <c>+</c> for zero); W PIC 9(25) holding 1: 24 zeros
    /// and 1; V PIC S9(19) holding -1: <c>-</c>, 18 zeros and 1. Mixed literal and items, three operands:
    /// <c>[00042|-005]</c>.</summary>
    public static readonly CilWitnessProgram DisplayForms = new("dispforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DISPFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 U PIC 9(5) VALUE 42.
        01 S PIC S9(3) VALUE -5.
        01 Z PIC S9(2) VALUE 0.
        01 W PIC 9(25) VALUE 1.
        01 V PIC S9(19) VALUE -1.
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY "ONE".
            DISPLAY "a" "b" "c" "d".
            DISPLAY "1" "2" "3" "4" "5" "6".
            DISPLAY U.
            DISPLAY S.
            DISPLAY Z.
            DISPLAY W.
            DISPLAY V.
            DISPLAY "[" U "|" S "]".
            STOP RUN.
        """), "§2023:14.9.11.4 GR1, GR6, GR10 (DOC-A.1-56)",
        "ONE\nabcd\n123456\n00042\n-005\n+00\n0000000000000000000000001\n-0000000000000000001\n[00042|-005]\n");

    /// <summary>WITH NO ADVANCING (§2023:14.9.11.4 GR9): the device is not reset to the next line, so three displays
    /// make one line, <c>abc</c>, and the fourth, which advances (GR10), ends it: <c>abcd</c>. A numeric item WITH NO
    /// ADVANCING: <c>007</c> and then <c>!</c> on the same line.</summary>
    public static readonly CilWitnessProgram DisplayNoAdvancing = new("dispnoadv", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DISPNOADV.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(3) VALUE 7.
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY "a" WITH NO ADVANCING.
            DISPLAY "b" WITH NO ADVANCING.
            DISPLAY "c" WITH NO ADVANCING.
            DISPLAY "d".
            DISPLAY N WITH NO ADVANCING.
            DISPLAY "!".
            STOP RUN.
        """), "§2023:14.9.11.4 GR9, GR10", "abcd\n007!\n");

    /// <summary>DISPLAY UPON the error device: the operand goes to the device SYSERR names (§2023:14.9.11.4 GR1), standard
    /// error, so standard output carries only the lines displayed on the standard display device (GR8):
    /// <c>before</c> and <c>after</c>.</summary>
    public static readonly CilWitnessProgram DisplayUponSyserr = new("dispsyserr", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DISPSYSERR.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            SYSERR IS ERR-DEV.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC S9(3) VALUE -12.
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY "before".
            DISPLAY "to-err " N UPON ERR-DEV.
            DISPLAY "after".
            STOP RUN.
        """), "§2023:14.9.11.4 GR1, GR8", "before\nafter\n") { Stderr = "to-err -012\n" };

    // ── MOVE ───────────────────────────────────────────────────────────────────────

    /// <summary>MOVE to several receivers, in the order written (§2023:14.9.25.4 GR1), from a negative literal and from
    /// items, into narrow and wide (more than 18 digits) receivers. MOVE -42 TO U S W: U unsigned takes the absolute value
    /// (§2023:14.9.25.4 GR6d.2.b), <c>042</c>; S signed keeps the sign (§2023:14.9.25.4 GR6d.2.a), <c>-042</c>; W PIC S9(20),
    /// <c>-00000000000000000042</c>. MOVE S TO T, T PIC 9(2): the absolute value truncated to two low-order digits
    /// (§2023:14.6.8.2), <c>42</c>. MOVE W TO S2, S2 PIC S9(5): <c>-00042</c>. MOVE 98765432109876543210 TO W: twenty digits,
    /// the literal's positive sign, <c>+98765432109876543210</c>. MOVE W TO S: the three low-order digits, <c>+210</c>.</summary>
    public static readonly CilWitnessProgram MoveForms = new("moveforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MOVEFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 U PIC 9(3) VALUE 1.
        01 S PIC S9(3) VALUE 1.
        01 W PIC S9(20) VALUE 1.
        01 T PIC 9(2) VALUE 1.
        01 S2 PIC S9(5) VALUE 1.
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE -42 TO U S W.
            DISPLAY U " " S " " W.
            MOVE S TO T.
            MOVE W TO S2.
            DISPLAY T " " S2.
            MOVE 98765432109876543210 TO W.
            DISPLAY W.
            MOVE W TO S.
            DISPLAY S.
            STOP RUN.
        """), "§2023:14.9.25.4 GR1, GR6; §2023:14.6.8.2",
        "042 -042 -00000000000000000042\n42 -00042\n+98765432109876543210\n+210\n");

    /// <summary>MOVE and DISPLAY under COBOL-85, ended by STOP RUN, by the 1985 text: MOVE -7 TO S U places the sending
    /// sign in the signed receiver and moves the absolute value to the unsigned one (§1985:VI.6.19.4 GR4b): <c>-007</c>,
    /// <c>007</c> in DOC-A.1-56's decimal form, the default at every edition. STOP RUN ends the run unit before the next
    /// sentence (§1985:VI.6.24.4 GR1).</summary>
    public static readonly CilWitnessProgram MoveAt85 = new("move85", 85, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MOVE85.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 S PIC S9(3) VALUE 1.
        01 U PIC 9(3) VALUE 1.
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE -7 TO S U.
            DISPLAY S " " U.
            STOP RUN.
            DISPLAY "NOT REACHED".
        """), "§1985:VI.6.19.4 GR4b, §1985:VI.6.24.4 GR1", "-007 007\n");

    // ── Group records ─────────────────────────────────────────────────────────────

    /// <summary>A group MOVE. A move whose operands are groups "is treated exactly as if it were an alphanumeric to alphanumeric elementary move, except that there is no conversion
    /// of data from one form of internal representation to another" (§2023:14.9.25.4 GR4), so MOVE G TO H places G's four characters, <c>1234</c>, in H's four positions, and
    /// MOVE H TO M places them in the alphanumeric item M, <c>1234</c> (§2023:14.9.11.4 GR1 transfers its content). MOVE 56 TO D changes H to <c>1256</c>.</summary>
    public static readonly CilWitnessProgram GroupMove = new("groupmove", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. GROUPMOVE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 G.
            05 A PIC 9(2) VALUE 12.
            05 B PIC 9(2) VALUE 34.
        01 H.
            05 C PIC 9(2).
            05 D PIC 9(2).
        01 M PIC X(4).
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE G TO H.
            MOVE H TO M.
            DISPLAY M.
            MOVE 56 TO D.
            MOVE H TO M.
            DISPLAY M.
            STOP RUN.
        """), "§2023:14.9.25.4 GR4; §2023:14.9.11.4 GR1", "1234\n1256\n");

    /// <summary>A bit group and a national group in a MOVE. "Bit group items and national group items are treated as elementary items in the MOVE statement" (§2023:14.9.25.4 GR4,
    /// NOTE 1), so MOVE BG TO BM is an elementary move of three boolean positions, <c>101</c>, and MOVE NG TO NM an elementary move of three national positions, <c>ABC</c>.</summary>
    public static readonly CilWitnessProgram BitAndNationalGroups = new("bitnatgroups", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. BITNATGROUPS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 BG.
            05 B1 PIC 1 USAGE BIT VALUE B"1".
            05 B2 PIC 1 USAGE BIT VALUE B"0".
            05 B3 PIC 1 USAGE BIT VALUE B"1".
        01 BM PIC 1(3) USAGE BIT.
        01 NG.
            05 N1 PIC N(2) VALUE N"AB".
            05 N2 PIC N(1) VALUE N"C".
        01 NM PIC N(3).
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE BG TO BM.
            DISPLAY BM.
            MOVE NG TO NM.
            DISPLAY NM.
            STOP RUN.
        """), "§2023:14.9.25.4 GR4, NOTE 1", "101\nABC\n");

    // ── ADD ───────────────────────────────────────────────────────────────────────

    /// <summary>ADD with a receiver that is also an operand: the initial evaluation is done once, before any receiver is
    /// stored (§2023:14.7.7 GR4), so ADD A A TO A B with A 1 and B 10 sums 1 + 1 = 2 (§2023:14.9.2.4 GR1), A becomes 3 and
    /// B 12 (not 16, which re-reading A after its store would give). ADD -50 TO S, S -42: <c>-092</c>. ADD 7 TO R ROUNDED,
    /// an integer result, is exact: R 7 becomes <c>14</c>. ADD 1 2 3 TO A: 3 + 6 = <c>09</c>.</summary>
    public static readonly CilWitnessProgram AddForms = new("addforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ADDFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9(2) VALUE 1.
        01 B PIC 9(2) VALUE 10.
        01 S PIC S9(3) VALUE -42.
        01 R PIC 9(2) VALUE 7.
        PROCEDURE DIVISION.
        MAIN-PARA.
            ADD A A TO A B.
            DISPLAY A " " B.
            ADD -50 TO S.
            DISPLAY S.
            ADD 7 TO R ROUNDED.
            DISPLAY R.
            ADD 1 2 3 TO A.
            DISPLAY A.
            STOP RUN.
        """), "§2023:14.7.7 GR4, §2023:14.9.2.4 GR1", "03 12\n-092\n14\n09\n");

    /// <summary>ADD under COBOL 2002, the first edition whose unphrased size error is fatal, so the arm admits it
    /// (DialectBehavior.UnphrasedSizeErrorIsFatal): the initial evaluation is 2 + 3 = 5 (§2002:14.8.2.3 GR1), A 10 becomes
    /// <c>15</c> and B -4 becomes <c>+01</c>, in DOC-A.1-56's decimal form, the default at every edition.</summary>
    public static readonly CilWitnessProgram AddAt2002 = new("add2002", 2002, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ADD2002.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9(2) VALUE 10.
        01 B PIC S9(2) VALUE -4.
        PROCEDURE DIVISION.
        MAIN-PARA.
            ADD 2 3 TO A B.
            DISPLAY A " " B.
            STOP RUN.
        """), "§2002:14.8.2.3 GR1", "15 +01\n");

    /// <summary>ADD under COBOL 2014, by the 2014 text: the same program gives the same values (§2014:14.9.2.3 GR1):
    /// <c>15 +01</c>.</summary>
    public static readonly CilWitnessProgram AddAt2014 = new("add2014", 2014, AddAt2002.Source.Replace("ADD2002", "ADD2014", StringComparison.Ordinal),
        "§2014:14.9.2.3 GR1", "15 +01\n");

    // ── The arithmetic statements: SIZE ERROR, REMAINDER, ROUNDED, COMPUTE ───────

    /// <summary>ADD with both phrases. 998 + 5 = 1003 does not fit PIC 9(3): the size error condition exists, the resultant keeps 998 and control passes to the ON SIZE
    /// ERROR imperative (§2023:14.7.5 GR8 rules 2 and 3), so <c>SE 998</c>; SUBTRACT 1 leaves 997, and 997 + 2 = 999 fits, so the NOT ON SIZE ERROR imperative runs after the store: <c>OK 999</c>.</summary>
    public static readonly CilWitnessProgram AddSizeError = new("addsizeerror", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ADDSIZEERROR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(3) VALUE 998.
        PROCEDURE DIVISION.
        MAIN-PARA.
            ADD 5 TO N
                ON SIZE ERROR DISPLAY "SE " N
                NOT ON SIZE ERROR DISPLAY "OK " N
            END-ADD.
            SUBTRACT 1 FROM N.
            ADD 2 TO N
                ON SIZE ERROR DISPLAY "SE " N
                NOT ON SIZE ERROR DISPLAY "OK " N
            END-ADD.
            STOP RUN.
        """), "§2023:14.7.5 GR8", "SE 998\nOK 999\n");

    /// <summary>DIVIDE ... REMAINDER. 17 / 5 stores the quotient 3 and the remainder 17 - (3 * 5) = 2 (§2023:14.9.12.4 GR6 c and GR7): <c>3 2</c>.</summary>
    public static readonly CilWitnessProgram DivideRemainder = new("divremainder", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DIVREMAINDER.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 Q PIC 9.
        01 R PIC 9.
        PROCEDURE DIVISION.
        MAIN-PARA.
            DIVIDE 17 BY 5 GIVING Q REMAINDER R.
            DISPLAY Q " " R.
            STOP RUN.
        """), "§2023:14.9.12.4 GR6c, §2023:14.9.12.4 GR7", "3 2\n");

    /// <summary>A zero divisor is a size error before either store (§2023:14.7.5 GR8 rule 1): the quotient and the remainder keep their content and the ON SIZE ERROR imperative
    /// runs: <c>SE 3 2</c>.</summary>
    public static readonly CilWitnessProgram DivideByZeroRemainder = new("divzero", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DIVZERO.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 Q PIC 9 VALUE 3.
        01 R PIC 9 VALUE 2.
        01 Z PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        MAIN-PARA.
            DIVIDE 17 BY Z GIVING Q REMAINDER R
                ON SIZE ERROR DISPLAY "SE " Q " " R
            END-DIVIDE.
            STOP RUN.
        """), "§2023:14.7.5 GR8", "SE 3 2\n");

    /// <summary>COMPUTE with the phrase and literal operands only. 500 + 600 = 1100 does not fit PIC 999: R keeps 7 and the ON SIZE ERROR imperative runs (§2023:14.7.5 GR8 rules 2
    /// and 3): <c>SE 007</c>.</summary>
    public static readonly CilWitnessProgram ComputeSizeError = new("computesizeerror", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. COMPUTESIZEERROR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 R PIC 999 VALUE 7.
        PROCEDURE DIVISION.
        MAIN-PARA.
            COMPUTE R = 500 + 600
                ON SIZE ERROR DISPLAY "SE " R
                NOT ON SIZE ERROR DISPLAY "OK " R
            END-COMPUTE.
            STOP RUN.
        """), "§2023:14.7.5 GR8", "SE 007\n");

    /// <summary>ROUNDED. 7 / 2 = 3.5 into PIC 9 with ROUNDED and no MODE takes the DEFAULT ROUNDED mode, NEAREST-AWAY-FROM-ZERO (§2023:14.7.4.3 GR1, §2023:11.9.6.3 GR2), so the
    /// value two equally near is the one farther from zero: 4 (GR4). Without ROUNDED the store truncates (GR2): 3. NEAREST-EVEN takes 5 / 2 = 2.5 to the even 2 (GR5).</summary>
    public static readonly CilWitnessProgram RoundedModes = new("roundedmodes", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ROUNDEDMODES.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9.
        01 B PIC 9.
        01 C PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        MAIN-PARA.
            COMPUTE A ROUNDED = 7 / 2.
            COMPUTE B = 7 / 2.
            COMPUTE C ROUNDED MODE IS NEAREST-EVEN = 5 / 2.
            DISPLAY A " " B " " C.
            STOP RUN.
        """), "§2023:14.7.4.3 GR1, §2023:14.7.4.3 GR4, §2023:14.7.4.3 GR5, §2023:14.7.4.3 GR2", "4 3 2\n");

    /// <summary>COMPUTE. The expression <c>2 + 3 * 4</c> is evaluated by the order of precedence, multiplication before addition: 14; <c>(2 + 3) * 4 ** 2</c> raises before it
    /// multiplies: 5 * 16 = 80 (§2023:8.8.1.2 GR2).</summary>
    public static readonly CilWitnessProgram ComputeExpressions = new("computeexpr", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. COMPUTEEXPR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 R PIC 99.
        01 S PIC 99.
        PROCEDURE DIVISION.
        MAIN-PARA.
            COMPUTE R = 2 + 3 * 4.
            COMPUTE S = (2 + 3) * 4 ** 2.
            DISPLAY R " " S.
            STOP RUN.
        """), "§2023:8.8.1.2 GR2", "14 80\n");

    // ── GOBACK before the end ────────────────────────────────────────────────────

    /// <summary>GOBACK in the middle of a paragraph of a main program, followed by a DISPLAY and a second paragraph: a
    /// program not under the control of a calling runtime element operates as if executing a STOP statement
    /// (§2023:14.9.18.4 GR3), so nothing after the GOBACK runs and the run unit ends normally (§2023:14.9.42.4 GR4):
    /// <c>before</c>, exit status 0.</summary>
    public static readonly CilWitnessProgram GobackMidParagraph = new("gobackmid", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. GOBACKMID.
        PROCEDURE DIVISION.
        FIRST-PARA.
            DISPLAY "before".
            GOBACK.
            DISPLAY "not reached".
        SECOND-PARA.
            DISPLAY "not reached either".
            STOP RUN.
        """), "§2023:14.9.18.4 GR3, §2023:14.9.42.4 GR4", "before\n");

    // ── The arms no other witness observes ──────────────────────────────────────────────────────────────────────────────

    /// <summary>DISPLAY UPON the error device WITH NO ADVANCING (§2023:14.9.11.4 GR9 on the device SYSERR names, GR1): the
    /// next DISPLAY on that device continues the line, so standard error carries <c>e1e2</c> and one advance. Items with no
    /// VALUE clause: their initial value is undefined (§2023:A.2 item 19, which refers to §2023:13.18.63.4 GR4), so any value
    /// conforms; WiseOwl COBOL starts a numeric DISPLAY item at zero in every back end (the C# back end's field default and
    /// the IL emitter's, which prints the same initial value from the tree), and the equivalence test holds the three back ends equal:
    /// Z PIC S9(3) is <c>+000</c>, U PIC 9(2) <c>00</c>.</summary>
    public static readonly CilWitnessProgram ErrorDeviceNoAdvancingAndNoValue = new("errnoadv", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ERRNOADV.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            SYSERR IS ERR-DEV.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 Z PIC S9(3).
        01 U PIC 9(2).
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY "e1" UPON ERR-DEV WITH NO ADVANCING.
            DISPLAY "e2" UPON ERR-DEV.
            DISPLAY Z " " U.
            STOP RUN.
        """), "§2023:14.9.11.4 GR1, GR9; §2023:A.2", "+000 00\n") { Stderr = "e1e2\n" };

    // ── Numeric values: the nodes of the numeric families ──────────────────────────────────────────────────────────

    /// <summary>MOVE between a binary, a packed-decimal, a floating-point, a numeric-edited and a zoned item (the numeric nodes of the BinaryPackedData, FloatingData and
    /// EditedData families). A numeric MOVE stores the sending value into the receiver (§2023:14.9.25.4 GR6): P is 7.5, so B is 7.5 (<c>+0000007.50</c>); F is the
    /// single-precision 1.5, so B is 1.5; E holds 5.25 (the edited item's value is its de-edited number, GR6c), so B is 5.25. Then B (5.25) moves to P, S9(5)V9, which
    /// has one fractional place: the value is truncated, never rounded, without ROUNDED (§2023:14.6.8.2 GR4), so P is 5.2 (<c>+00005.2</c>); to F, 5.25, which a single
    /// holds exactly; to A, S9(4)V99, 5.25 (<c>+0005.25</c>). The device forms are the implementor-defined conversion of §2023:14.9.11.4 GR1 (docs/conformance/7/DOC-A.1-56.md).</summary>
    public static readonly CilWitnessProgram NumericItemForms = new("numitems", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NUMITEMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC S9(4)V99 COMP VALUE 12.5.
        01 P PIC S9(5)V9 COMP-3 VALUE 7.5.
        01 F COMP-1 VALUE 1.5.
        01 E PIC ZZZ9.99 VALUE 5.25.
        01 B PIC S9(7)V99.
        PROCEDURE DIVISION.
            MOVE P TO B
            DISPLAY B
            MOVE F TO B
            DISPLAY B
            MOVE E TO B
            DISPLAY B
            MOVE B TO P
            MOVE B TO F
            MOVE B TO A
            DISPLAY A " " P " " F
            STOP RUN.
        """), "§2023:14.9.25.4 GR6, §2023:14.6.8.2 GR4, §2023:14.9.11.4 GR1", "+0000007.50\n+0000001.50\n+0000005.25\n+0005.25 +00005.2 5.25\n");

    /// <summary>MOVE of a binary item and of a COMP-2 item into a zoned item, then of the zoned item into a numeric-edited one (§2023:14.9.25.4 GR6): A is 12.5, so B is
    /// 12.5; C is 2.5 (a binary64 holds it exactly), so B is 2.5 (<c>+0000002.50</c>); the edited item E, ZZZ9.99, receives 2.50 with its leading zero positions
    /// suppressed to spaces (§2023:13.18.40.4 GR14d), <c>   2.50</c>. A's device form is <c>+0012.50</c>.</summary>
    public static readonly CilWitnessProgram NumericEditedAndFloat = new("numedit", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NUMEDIT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC S9(4)V99 COMP VALUE 12.5.
        01 B PIC S9(7)V99 VALUE 3.25.
        01 C COMP-2 VALUE 2.5.
        01 E PIC ZZZ9.99.
        PROCEDURE DIVISION.
            MOVE A TO B
            MOVE C TO B
            MOVE B TO E
            DISPLAY A " " B " " E
            STOP RUN.
        """), "§2023:14.9.25.4 GR6, §2023:13.18.40.4 GR14d, §2023:14.9.11.4 GR1", "+0012.50 +0000002.50    2.50\n");

    // ── Character-position statements: the nodes of the StringHandling family ──────────────────────────────────────────────

    /// <summary>STRING (§2023:14.9.43.4): "AB" and "CD" DELIMITED BY SIZE transfer from the leftmost position of R (GR3a, GR5), and "only the portion of the data item
    /// referenced by identifier-3 that was referenced during the execution of the STRING statement is changed" (GR7), so R is <c>ABCDZZZZZZ</c>. SRC DELIMITED BY "."
    /// transfers the characters before the delimiter (GR3b), <c>PQ</c>, over the front of R: <c>PQCDZZZZZZ</c>. Ten characters into the four positions of S: the fifth character
    /// finds the pointer past the receiver (GR8), no more data is transferred, S is <c>0123</c> and the ON OVERFLOW phrase runs (GR8a, GR8c), the NOT phrase is ignored (GR8e), so
    /// <c>OVERFLOW</c> is shown. Two characters into S fit: the NOT ON OVERFLOW phrase runs (GR9), <c>FITS</c>, and S keeps its other positions (GR7): <c>AB23</c>.</summary>
    public static readonly CilWitnessProgram StringForms = new("strform", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. STRFORM.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 R PIC X(10) VALUE "ZZZZZZZZZZ".
        01 S PIC X(4) VALUE "WXYZ".
        01 SRC PIC X(6) VALUE "PQ.RST".
        PROCEDURE DIVISION.
        MAIN-PARA.
            STRING "AB" "CD" DELIMITED BY SIZE INTO R
            DISPLAY R
            STRING SRC DELIMITED BY "." INTO R
            DISPLAY R
            STRING "0123456789" DELIMITED BY SIZE INTO S
                ON OVERFLOW DISPLAY "OVERFLOW"
                NOT ON OVERFLOW DISPLAY "FITS"
            END-STRING
            DISPLAY S
            STRING "AB" DELIMITED BY SIZE INTO S
                ON OVERFLOW DISPLAY "OVERFLOW"
                NOT ON OVERFLOW DISPLAY "FITS"
            END-STRING
            DISPLAY S
            STOP RUN.
        """), "§2023:14.9.43.4 GR3a, GR3b, GR7, GR8, GR9", "ABCDZZZZZZ\nPQCDZZZZZZ\nOVERFLOW\n0123\nFITS\nAB23\n");

    /// <summary>UNSTRING (§2023:14.9.48.4): SRC <c>AB,CD,E</c> is examined from the leftmost position (GR11a) to the delimiter "," (GR11b); the characters examined, excluding the
    /// delimiter, move into the receiving area by the MOVE rules (GR11c), so R1 is <c>AB</c> space-filled to four positions; DELIMITER IN receives the delimiting character (GR11d),
    /// D1 is <c>,</c>; the examination resumes after the delimiter (GR11f), R2 is <c>CD</c> and D2 <c>,</c>; R3 takes <c>E</c>, the end of the sender ending the examination (GR11b,
    /// GR11g). ONE is <c>Q,</c>: its single character before the delimiter fills R1 (<c>Q</c> and three spaces) and every character was examined, so no overflow arises (GR15) and the
    /// NOT ON OVERFLOW phrase runs. The last UNSTRING has one receiving area, full while <c>CD,E</c> of SRC remains unexamined: the overflow (GR15b) runs the ON OVERFLOW phrase (GR16c)
    /// and ignores the NOT phrase (GR16e), R1 is <c>AB</c>.</summary>
    public static readonly CilWitnessProgram UnstringForms = new("unsform", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. UNSFORM.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 SRC PIC X(7) VALUE "AB,CD,E".
        01 ONE PIC X(2) VALUE "Q,".
        01 R1 PIC X(4) VALUE "1111".
        01 R2 PIC X(4) VALUE "2222".
        01 R3 PIC X(4) VALUE "3333".
        01 D1 PIC X VALUE "?".
        01 D2 PIC X VALUE "?".
        PROCEDURE DIVISION.
        MAIN-PARA.
            UNSTRING SRC DELIMITED BY ","
                INTO R1 DELIMITER IN D1 R2 DELIMITER IN D2 R3
            DISPLAY R1 "|" R2 "|" R3 "|" D1 "|" D2
            UNSTRING ONE DELIMITED BY "," INTO R1
                ON OVERFLOW DISPLAY "OVERFLOW"
                NOT ON OVERFLOW DISPLAY "FITS"
            END-UNSTRING
            DISPLAY R1
            UNSTRING SRC DELIMITED BY "," INTO R1
                ON OVERFLOW DISPLAY "OVERFLOW"
                NOT ON OVERFLOW DISPLAY "FITS"
            END-UNSTRING
            DISPLAY R1
            STOP RUN.
        """), "§2023:14.9.48.4 GR11a, GR11b, GR11c, GR11d, GR11f, GR11g, GR15b, GR16", "AB  |CD  |E   |,|,\nFITS\nQ   \nOVERFLOW\nAB  \n");

    /// <summary>UNSTRING with ALL and contiguous delimiters (§2023:14.9.48.4): with ALL "*", "one occurrence or two or more contiguous occurrences of literal-1 ... are treated as if they
    /// were only one occurrence" (GR7), so <c>A***B</c> gives R1 <c>A</c> and R2 <c>B</c>, space-filled. Without ALL, "when any examination encounters two contiguous delimiters, the
    /// current receiving area shall be space-filled if it is described as ... alphanumeric" (GR8), so <c>C,,D</c> gives R1 <c>C</c>, R2 four spaces and R3 <c>D</c>.</summary>
    public static readonly CilWitnessProgram UnstringAllAndContiguous = new("unsall", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. UNSALL.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 STARS PIC X(5) VALUE "A***B".
        01 COMMAS PIC X(4) VALUE "C,,D".
        01 R1 PIC X(4) VALUE "1111".
        01 R2 PIC X(4) VALUE "2222".
        01 R3 PIC X(4) VALUE "3333".
        PROCEDURE DIVISION.
        MAIN-PARA.
            UNSTRING STARS DELIMITED BY ALL "*" INTO R1 R2
            DISPLAY R1 "|" R2
            UNSTRING COMMAS DELIMITED BY "," INTO R1 R2 R3
            DISPLAY R1 "|" R2 "|" R3
            STOP RUN.
        """), "§2023:14.9.48.4 GR7, GR8", "A   |B   \nC   |    |D   \n");

    /// <summary>INSPECT REPLACING and CONVERTING (§2023:14.9.22.4). T is <c>ABACABA</c>. REPLACING ALL "A" BY "9" BEFORE INITIAL "C" restricts the comparison to the characters before
    /// the first "C" (GR9b), so only the first two A's, positions 1 and 3, are replaced (GR17b): <c>9B9CABA</c>. REPLACING FIRST "A" BY "-" AFTER INITIAL "C" compares only the
    /// characters after the first "C" (GR9c), and replaces the leftmost A among them (GR17d), position 5: <c>9B9C-BA</c>. V is <c>0012</c>: LEADING "0" BY "*" replaces the first and each
    /// contiguous following "0" at the start (GR17c), <c>**12</c>. CONVERTING "ABC" TO "xyz" replaces each A by x, each B by y and each C by z (GR20): <c>ABCABC</c> becomes <c>xyzxyz</c>.</summary>
    public static readonly CilWitnessProgram InspectForms = new("inspform", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INSPFORM.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 T PIC X(7) VALUE "ABACABA".
        01 U PIC X(6) VALUE "ABCABC".
        01 V PIC X(4) VALUE "0012".
        PROCEDURE DIVISION.
        MAIN-PARA.
            INSPECT T REPLACING ALL "A" BY "9" BEFORE INITIAL "C"
            DISPLAY T
            INSPECT T REPLACING FIRST "A" BY "-" AFTER INITIAL "C"
            DISPLAY T
            INSPECT V REPLACING LEADING "0" BY "*"
            DISPLAY V
            INSPECT U CONVERTING "ABC" TO "xyz"
            DISPLAY U
            STOP RUN.
        """), "§2023:14.9.22.4 GR9b, GR9c, GR17b, GR17c, GR17d, GR20", "9B9CABA\n9B9C-BA\n**12\nxyzxyz\n");
    // ── Data movement: ACCEPT ────────────────────────────────────────────────────────────────────────────

    /// <summary>ACCEPT from the standard input device with nothing on it, and from the clock. Format 1 transfers "the same size as the receiving data item" from the device
    /// (§2023:14.9.1.4 GR3), aligned left (GR4a); with the input exhausted every position is a space, so A, PIC X(5), holds five spaces. The fixed-point receiver N, PIC 9(3),
    /// takes GR1's implementor-defined conversion (docs/conformance/7/DOC-A.1-1.md: the record read back as DISPLAY's decimal form), and a record of spaces is zero, <c>000</c>.
    /// Format 2 stores the clock reading
    /// into the conceptual unsigned integer item of GR12's one digit and then MOVEs it to D (GR6); the reading is nondeterministic, so the witness runs the statement and
    /// shows its own bracket, the shape under test being that the fill and the MOVE print under both IL writers.</summary>
    public static readonly CilWitnessProgram AcceptForms = new("acceptforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ACCEPTFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC X(5) VALUE "ABCDE".
        01 N PIC 9(3) VALUE 7.
        01 D PIC 9 VALUE 0.
        PROCEDURE DIVISION.
            ACCEPT A
            ACCEPT N
            ACCEPT D FROM DAY-OF-WEEK
            DISPLAY "[" A "] " N
            STOP RUN.
        """), "§2023:14.9.1.4 GR1, GR3, GR4a, GR6, GR12", "[     ] 000\n");

    /// <summary>SET of a condition-name. <c>SET F-ON TO TRUE</c> places the first literal of F-ON's VALUE clause, 1, in its conditional variable (§2023:14.9.39.4 GR6); <c>SET F-ON TO
    /// FALSE</c> places the literal of the FALSE phrase, 0 (GR7). DISPLAY after each shows F as <c>1</c> and then <c>0</c>.</summary>
    public static readonly CilWitnessProgram SetForms = new("setforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SETFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 F PIC 9 VALUE 5.
            88 F-ON VALUE 1 WHEN SET TO FALSE 0.
        PROCEDURE DIVISION.
            SET F-ON TO TRUE
            DISPLAY F
            SET F-ON TO FALSE
            DISPLAY F
            STOP RUN.
        """), "§2023:14.9.39.4 GR6, GR7", "1\n0\n");
    // ── Control flow: the nodes of the control-flow families ──────────────────────────────────

    /// <summary>GO TO ... DEPENDING ON (the AlterAndGoToDepending family). §2023:14.9.17.4 GR2: when the identifier's value is one of the integers 1 to n, control transfers to the procedure-name in that position;
    /// otherwise no transfer takes place and control passes to the next statement. A holds 7, so the
    /// first GO TO falls to <c>FALL</c>; B holds 2, so the second reaches the second paragraph, <c>P2</c>, which stops the run.</summary>
    public static readonly CilWitnessProgram GoToDepending = new("gotodep", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. GOTODEP.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9 VALUE 7.
        01 B PIC 9 VALUE 2.
        PROCEDURE DIVISION.
        MAIN-PARA.
            GO TO P1 P2 P3 DEPENDING ON A.
            DISPLAY "FALL".
            GO TO P1 P2 P3 DEPENDING ON B.
            DISPLAY "NOT HERE".
            STOP RUN.
        P1.
            DISPLAY "P1".
            STOP RUN.
        P2.
            DISPLAY "P2".
            STOP RUN.
        P3.
            DISPLAY "P3".
            STOP RUN.
        """), "§2023:14.9.17.4 GR2", "FALL\nP2\n");

    /// <summary>An out-of-line PERFORM of a range with TIMES, and a bare out-of-line PERFORM (the PerformAndGoTo family). §2023:14.9.28.4 GR9: the range P1 THRU P2 executes
    /// twice, each time P1 then P2: <c>A B A B</c>; control then returns to the statement after the PERFORM (GR5): <c>DONE</c>; the bare PERFORM of P1 runs it once: <c>A</c>.
    /// A paragraph's end is the next paragraph header (§2023:14.6.3), so P1 does not run P2 when performed alone.</summary>
    public static readonly CilWitnessProgram PerformTimes = new("perftimes", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PERFTIMES.
        PROCEDURE DIVISION.
        MAIN-PARA.
            PERFORM P1 THRU P2 2 TIMES.
            DISPLAY "DONE".
            PERFORM P1.
            STOP RUN.
        P1.
            DISPLAY "A".
        P2.
            DISPLAY "B".
        """), "§2023:14.9.28.4 GR5, GR8, GR9; §2023:14.6.3", "A\nB\nA\nB\nDONE\nA\n");

    /// <summary>PERFORM ... VARYING (the PerformAndGoTo family; its UNTIL condition is the conditions family's). §2023:14.9.28.4 GR10 and GR13: with TEST BEFORE the condition is
    /// tested before each execution, and I is first set to 1 then augmented by 1 after each, so the range runs for 1, 2 and 3 and stops when I reaches 4: <c>1 2 3</c>; I is then 4.</summary>
    public static readonly CilWitnessProgram PerformVarying = new("perfvary", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PERFVARY.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 I PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        MAIN-PARA.
            PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
                DISPLAY I
            END-PERFORM.
            DISPLAY I.
            STOP RUN.
        """), "§2023:14.9.28.4 GR10, GR12, GR13", "1\n2\n3\n4\n");

    /// <summary>An inline PERFORM UNTIL with the TEST BEFORE phrase implied (the PerformAndGoTo family; its condition is the conditions family's). §2023:14.9.28.4 GR10: the statements
    /// are performed until N = 3 is true, the condition tested before each pass, so they run for N 0, 1 and 2, each adding 1 and displaying N: <c>1 2 3</c>; the condition is then
    /// true and control passes to the end of the PERFORM: <c>END</c>. The PERFORM encloses statements, so its code after them (the test) resumes its own sequence point.</summary>
    public static readonly CilWitnessProgram PerformUntil = new("perfuntil", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PERFUNTIL.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        MAIN-PARA.
            PERFORM UNTIL N = 3
                ADD 1 TO N
                DISPLAY N
            END-PERFORM.
            DISPLAY "END".
            STOP RUN.
        """), "§2023:14.9.28.4 GR10", "1\n2\n3\nEND\n");

    /// <summary>An inline PERFORM WITH TEST AFTER (the PerformAndGoTo family). §2023:14.9.28.4 GR10: with TEST AFTER the PERFORM functions as with TEST BEFORE except that the
    /// condition is tested after the statements execute, so they run once although N > 3 is already true when the PERFORM is entered: N becomes 6, <c>6</c>; the condition is then
    /// true and control passes to the end of the PERFORM: <c>END</c>. The test follows the statements, so it resumes the PERFORM's point.</summary>
    public static readonly CilWitnessProgram PerformTestAfter = new("perfafter", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PERFAFTER.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9 VALUE 5.
        PROCEDURE DIVISION.
        MAIN-PARA.
            PERFORM WITH TEST AFTER UNTIL N > 3
                ADD 1 TO N
                DISPLAY N
            END-PERFORM.
            DISPLAY "END".
            STOP RUN.
        """), "§2023:14.9.28.4 GR10", "6\nEND\n");

    /// <summary>EVALUATE (the IfAndEvaluate family; its comparisons are the conditions family's). §2023:14.9.13.4 GR4: the WHEN phrases are processed left to right and the first satisfied is selected (GR5a),
    /// and the statement ends with its statements (GR5c); N is 2, so <c>TWO</c>; with no WHEN selected, WHEN OTHER (GR5b) selects <c>OTHER</c> (M is 9).</summary>
    public static readonly CilWitnessProgram EvaluateForms = new("evalforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. EVALFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9 VALUE 2.
        01 M PIC 9 VALUE 9.
        PROCEDURE DIVISION.
        MAIN-PARA.
            EVALUATE N
                WHEN 1 DISPLAY "ONE"
                WHEN 2 DISPLAY "TWO"
                WHEN OTHER DISPLAY "OTHER"
            END-EVALUATE.
            EVALUATE M
                WHEN 1 DISPLAY "ONE"
                WHEN 2 DISPLAY "TWO"
                WHEN OTHER DISPLAY "OTHER"
            END-EVALUATE.
            STOP RUN.
        """), "§2023:14.9.13.4 GR4, GR5", "TWO\nOTHER\n");

    /// <summary>SEARCH and SEARCH ALL (the Search family; its WHEN conditions are the conditions family's). The table holds 1, 3, 5, 7, 9. §2023:14.9.37.4 GR1a and GR4: the serial
    /// search of 5 from the first occurrence runs the WHEN statements at the occurrence that satisfies it, the index remaining set there (3), so <c>FOUND</c> and 3; and "the process
    /// is then repeated" through each occurrence, so a value in no occurrence (4) makes the search unsuccessful, the AT END phrase running (GR1b1), <c>NONE</c>. GR9: the SEARCH ALL of 7 on the ascending key
    /// finds the fourth occurrence, <c>FOUND</c> and 4, and 6, in no occurrence, takes the AT END phrase.</summary>
    public static readonly CilWitnessProgram SearchForms = new("searchforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SEARCHFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TBL.
            05 E PIC 9 OCCURS 5 ASCENDING KEY IS E INDEXED BY IX.
        01 N PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE 1 TO E (1) MOVE 3 TO E (2) MOVE 5 TO E (3)
            MOVE 7 TO E (4) MOVE 9 TO E (5)
            SET IX TO 1
            SEARCH E
                AT END DISPLAY "NONE"
                WHEN E (IX) = 5 DISPLAY "FOUND"
            END-SEARCH
            SET N TO IX
            DISPLAY N
            SET IX TO 1
            SEARCH E
                AT END DISPLAY "NONE"
                WHEN E (IX) = 4 DISPLAY "FOUND"
            END-SEARCH
            SEARCH ALL E
                AT END DISPLAY "NONE"
                WHEN E (IX) = 7 DISPLAY "FOUND"
            END-SEARCH
            SET N TO IX
            DISPLAY N
            SEARCH ALL E
                AT END DISPLAY "NONE"
                WHEN E (IX) = 6 DISPLAY "FOUND"
            END-SEARCH
            STOP RUN.
        """), "§2023:14.9.37.4 GR1, GR3, GR4, GR9", "FOUND\n3\nNONE\nFOUND\n4\nNONE\n");

    /// <summary>SEARCH VARYING (§2023:14.9.37.4 GR3b): identifier-2, an integer data item, "is incremented by the value one at the same time" as the search index. Starting at occurrence 1, the
    /// occurrences 1 and 3 do not hold 5, so the item is incremented twice and the third occurrence is found: <c>FOUND</c>, then 2.</summary>
    public static readonly CilWitnessProgram SearchVarying = new("searchvarying", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SEARCHVARYING.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TBL.
            05 E PIC 9 OCCURS 5 INDEXED BY IX.
        01 K PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE 1 TO E (1) MOVE 3 TO E (2) MOVE 5 TO E (3)
            MOVE 7 TO E (4) MOVE 9 TO E (5)
            SET IX TO 1
            SEARCH E VARYING K
                AT END DISPLAY "NONE"
                WHEN E (IX) = 5 DISPLAY "FOUND"
            END-SEARCH
            DISPLAY K
            STOP RUN.
        """), "§2023:14.9.37.4 GR3b", "FOUND\n2\n");

    // ── Exception statements: RAISE, RESUME and the declarative that selects them ───────

    /// <summary>RAISE of an enabled nonfatal user-defined condition. The condition exists, the USE AFTER EXCEPTION CONDITION declarative for it runs (§2023:14.9.29.4 GR1;
    /// §2023:14.6.13.1.4 #3), shows <c>H</c>, and because the condition is nonfatal and the declarative completes normally control continues after the RAISE: <c>A</c>.</summary>
    public static readonly CilWitnessProgram RaiseDeclarative = new("raisedecl", 2023, Fixed(">>TURN EC-USER-RZ CHECKING ON\n") + Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RAISEDECL.
        PROCEDURE DIVISION.
        DECLARATIVES.
        HZ SECTION. USE AFTER EXCEPTION CONDITION EC-USER-RZ.
        HZ-P.
            DISPLAY "H".
        END DECLARATIVES.
        MAIN SECTION.
        MAIN-P.
            RAISE EXCEPTION EC-USER-RZ.
            DISPLAY "A".
            STOP RUN.
        """), "§2023:14.9.29.4 GR1", "H\nA\n");

    /// <summary>RESUME AT NEXT STATEMENT ends the declarative the RAISE selected, and control goes to the statement after the RAISE (§2023:14.9.33.4 GR2): <c>H</c> then <c>A</c>.</summary>
    public static readonly CilWitnessProgram RaiseResumeNext = new("raiseresume", 2023, Fixed(">>TURN EC-USER-RZ CHECKING ON\n") + Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RAISERESUME.
        PROCEDURE DIVISION.
        DECLARATIVES.
        HZ SECTION. USE AFTER EXCEPTION CONDITION EC-USER-RZ.
        HZ-P.
            DISPLAY "H".
            RESUME AT NEXT STATEMENT.
        END DECLARATIVES.
        MAIN SECTION.
        MAIN-P.
            RAISE EXCEPTION EC-USER-RZ.
            DISPLAY "A".
            STOP RUN.
        """), "§2023:14.9.33.4 GR2", "H\nA\n");

    // ── Pointers: ADDRESS OF, SET of a pointer, SET UP and DOWN, ALLOCATE and FREE ───────

    /// <summary>A data-pointer with no VALUE clause starts as null (§2023:13.18.63.4 GR4): <c>NULL</c>. ADDRESS OF W is the address of W (§2023:8.4.3.11.4 GR1), stored in P
    /// and in Q (§2023:14.9.39.4 GR12); SET P UP BY 2 adds two bytes to P's address (GR20) and so does SET Q UP BY 2, so the two reference the same address and are equal
    /// (§2023:8.8.4.2.16): <c>EQUAL</c>; Q moved down by 1 no longer is: <c>UNEQUAL</c>. ALLOCATE 4 CHARACTERS RETURNING Q obtains four bytes and sets Q to their address
    /// (§2023:14.9.3.4 GR4a), which is not NULL: <c>ALLOCATED</c>; FREE Q releases them and sets Q to NULL (§2023:14.9.15.4 GR1a): <c>FREED</c>. FREE of the NULL Q takes no
    /// action (GR1b), so EC-STORAGE-NOT-ALLOC, whose checking is not enabled here either way, is not raised and Q stays NULL: <c>STILL</c>. ALLOCATE of 0 characters sets P to
    /// NULL (§2023:14.9.3.4 GR2): <c>ZERO</c>.</summary>
    public static readonly CilWitnessProgram PointerForms = new("ptrforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PTRFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 P USAGE POINTER.
        01 Q USAGE POINTER.
        01 W PIC X(6) VALUE "ABCDEF".
        PROCEDURE DIVISION.
        MAIN-P.
            IF P = NULL DISPLAY "NULL" END-IF.
            SET P TO ADDRESS OF W.
            SET Q TO ADDRESS OF W.
            SET P UP BY 2.
            SET Q UP BY 2.
            IF P = Q DISPLAY "EQUAL" END-IF.
            SET Q DOWN BY 1.
            IF P NOT = Q DISPLAY "UNEQUAL" END-IF.
            ALLOCATE 4 CHARACTERS RETURNING Q.
            IF Q NOT = NULL DISPLAY "ALLOCATED" END-IF.
            FREE Q.
            IF Q = NULL DISPLAY "FREED" END-IF.
            FREE Q.
            IF Q = NULL DISPLAY "STILL" END-IF.
            ALLOCATE 0 CHARACTERS RETURNING P.
            IF P = NULL DISPLAY "ZERO" END-IF.
            STOP RUN.
        """), "§2023:8.4.3.11.4 GR1, §2023:14.9.39.4 GR12, §2023:14.9.39.4 GR20, §2023:8.8.4.2.16, §2023:14.9.3.4 GR4, §2023:14.9.15.4 GR1",
        "NULL\nEQUAL\nUNEQUAL\nALLOCATED\nFREED\nSTILL\nZERO\n");

    /// <summary>A based item over a pointer's address. ADDRESS OF W stored in P (§2023:14.9.39.4 GR12) and assigned to the based item R (GR13) makes R W's first four characters:
    /// <c>ABCD</c>. SET P UP BY 2 adds two bytes (GR20), and R assigned from it starts at W's third character: <c>CDEF</c>. ALLOCATE R RETURNING Q obtains four bytes and sets
    /// both R's address and Q to them (§2023:14.9.3.4 GR3, GR4a, GR4b), so moving to R leaves W as it was: <c>WXYZABCDEF</c>, and R's address equals Q (§2023:8.8.4.2.16):
    /// <c>SAME</c>. It waits on the reads of a based item's subordinates, which <c>PlaceTree</c> does not build yet, so the DISPLAY of R1 and R2 reads them through its door's text.</summary>
    public static readonly CilWitnessProgram PointerBased = new("ptrbased", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PTRBASED.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 P USAGE POINTER.
        01 Q USAGE POINTER.
        01 W PIC X(6) VALUE "ABCDEF".
        01 R BASED.
            05 R1 PIC X(2).
            05 R2 PIC X(2).
        PROCEDURE DIVISION.
        MAIN-P.
            SET P TO ADDRESS OF W.
            SET ADDRESS OF R TO P.
            DISPLAY R1 R2.
            SET P UP BY 2.
            SET ADDRESS OF R TO P.
            DISPLAY R1 R2.
            ALLOCATE R RETURNING Q.
            MOVE "WXYZ" TO R.
            DISPLAY R W.
            IF ADDRESS OF R = Q DISPLAY "SAME" END-IF.
            STOP RUN.
        """), "§2023:14.9.39.4 GR13, §2023:14.9.39.4 GR20, §2023:14.9.3.4 GR4", "ABCD\nCDEF\nWXYZABCDEF\nSAME\n");

    /// <summary>FREE of a data-pointer that addresses W, storage no ALLOCATE obtained, sets EC-STORAGE-NOT-ALLOC to exist (§2023:14.9.15.4 GR1c), a nonfatal condition
    /// (§2023:14.6.13.1.6, Table 13) whose checking is on, so its declarative runs (§2023:14.6.13.1.4 #3): <c>NOT-ALLOC</c>; it completes normally, and control continues after the
    /// FREE: <c>AFTER</c>. GR1c changes nothing, so P still addresses W: <c>KEPT</c>.</summary>
    public static readonly CilWitnessProgram FreeNotAllocated = new("ptrfreenotalloc", 2023, Fixed(">>TURN EC-STORAGE-NOT-ALLOC CHECKING ON\n") + Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PTRFREENA.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 W PIC X(4).
        01 P USAGE POINTER.
        PROCEDURE DIVISION.
        DECLARATIVES.
        NA SECTION. USE AFTER EXCEPTION CONDITION EC-STORAGE-NOT-ALLOC.
        NA-P.
            DISPLAY "NOT-ALLOC".
        END DECLARATIVES.
        MAIN SECTION.
        MAIN-P.
            SET P TO ADDRESS OF W.
            FREE P.
            DISPLAY "AFTER".
            IF P NOT = NULL DISPLAY "KEPT" END-IF.
            STOP RUN.
        """), "§2023:14.9.15.4 GR1c", "NOT-ALLOC\nAFTER\nKEPT\n");

    // ── EXTERNAL and GLOBAL data ───────

    /// <summary>The record E-REC is external in both programs, so INNER's E-REC is the same data (§2023:13.18.22.4 GR1), and G is a global name the contained INNER references
    /// without describing it (§2023:13.18.27.4 GR2). INNER shows the values EXTGLOB left: <c>ABC42</c>; it moves XYZ into the shared record and adds 1 to G (§2023:14.9.2.4 GR1),
    /// and after its GOBACK returns control (§2023:14.9.18.4 GR2) EXTGLOB shows both: <c>XYZ43</c>. It waits on the CALL and on the reads of an external record and a global item, which <c>PlaceTree</c> does not build yet, so DISPLAY reads them through its door's text.</summary>
    public static readonly CilWitnessProgram ExternalAndGlobal = new("extglobal", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. EXTGLOB.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 E-REC EXTERNAL.
            05 E1 PIC X(3).
        01 G PIC 9(2) GLOBAL VALUE 42.
        PROCEDURE DIVISION.
        MAIN-P.
            MOVE "ABC" TO E1.
            CALL "INNER".
            DISPLAY E1 G.
            STOP RUN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INNER.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 E-REC EXTERNAL.
            05 E1 PIC X(3).
        PROCEDURE DIVISION.
        INNER-P.
            DISPLAY E1 G.
            MOVE "XYZ" TO E1.
            ADD 1 TO G.
            GOBACK.
        END PROGRAM INNER.
        END PROGRAM EXTGLOB.
        """), "§2023:13.18.22.4 GR1, §2023:13.18.27.4 GR2", "ABC42\nXYZ43\n");

    /// <summary>V and its condition-names are global names (§2023:13.18.27.4 GR1), which the contained INNERP references without describing them (GR2). The group MOVE makes G's
    /// storage its image, so V is stored as its image and a SET of its condition-name encodes the value through V's numeric profile, which the containing program's class declares.
    /// SET V-ON TO TRUE places V-ON's VALUE literal 5 in V (§2023:14.9.39.4 GR6), so INNERP shows <c>+005</c>; SET V-OFF TO TRUE places 9, which OUTERP shows after INNERP
    /// returns: <c>+009</c> (a signed item's device form, DOC-A.1-56).</summary>
    public static readonly CilWitnessProgram GlobalConditionStore = new("globalcond", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OUTERP.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 G GLOBAL.
            05 V PIC S9(3).
                88 V-ON VALUE 5.
                88 V-OFF VALUE 9.
        PROCEDURE DIVISION.
        MAIN-P.
            MOVE "007" TO G.
            CALL "INNERP".
            DISPLAY V.
            STOP RUN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INNERP.
        PROCEDURE DIVISION.
        INNER-P.
            SET V-ON TO TRUE.
            DISPLAY V.
            SET V-OFF TO TRUE.
            GOBACK.
        END PROGRAM INNERP.
        END PROGRAM OUTERP.
        """), "§2023:13.18.27.4 GR1, §2023:13.18.27.4 GR2, §2023:14.9.39.4 GR6", "+005\n+009\n");

    // ── CALL and CANCEL ───────

    /// <summary>The activations of a contained program, by a literal and by an identifier's value (§2023:14.9.4.4 GR3b), each a CALL of INNER in its last-used state
    /// (§2023:14.2.3, INNER is not INITIAL): <c>IN1</c>, <c>IN2</c>. A program that cannot be located runs the ON EXCEPTION phrase (GR3h): <c>NF</c>; a successful call runs
    /// NOT ON EXCEPTION after the activation returns (GR3i): <c>IN3</c>, <c>OK</c>. After CANCEL the next CALL activates INNER in its initial state (§2023:14.9.5.4 GR3): <c>IN1</c>.</summary>
    public static readonly CilWitnessProgram CallForms = new("callforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. CALLFORMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 NM PIC X(5) VALUE "INNER".
        PROCEDURE DIVISION.
        MAIN-P.
            CALL "INNER".
            CALL NM.
            CALL "NOSUCH"
                ON EXCEPTION DISPLAY "NF"
                NOT ON EXCEPTION DISPLAY "FOUND"
            END-CALL.
            CALL "INNER"
                ON EXCEPTION DISPLAY "NF"
                NOT ON EXCEPTION DISPLAY "OK"
            END-CALL.
            CANCEL "INNER".
            CALL "INNER".
            STOP RUN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INNER.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 K PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        INNER-P.
            ADD 1 TO K.
            DISPLAY "IN" K.
            GOBACK.
        END PROGRAM INNER.
        END PROGRAM CALLFORMS.
        """), "§2023:14.9.4.4 GR3b, GR3h, GR3i; §2023:14.9.5.4 GR3", "IN1\nIN2\nNF\nIN3\nOK\nIN1\n");

    /// <summary>With EC-PROGRAM-NOT-FOUND checking enabled, a CALL of a program that cannot be located sets the exception status (§2023:14.6.13.1.1) and its ON EXCEPTION
    /// phrase takes the condition (§2023:14.9.4.4 GR3h item 1, §2023:14.6.13.1.3 #1): <c>NF</c>, then the status names it (§2023:15.33.3 rule 1, 31 positions):
    /// <c>EC-PROGRAM-NOT-FOUND</c>.</summary>
    public static readonly CilWitnessProgram CallChecked = new("callchecked", 2023, Fixed(">>TURN EC-PROGRAM-NOT-FOUND CHECKING ON\n") + Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. CALLCHECKED.
        PROCEDURE DIVISION.
        MAIN-P.
            CALL "NOSUCH"
                ON EXCEPTION DISPLAY "NF"
            END-CALL.
            DISPLAY FUNCTION EXCEPTION-STATUS.
            STOP RUN.
        """), "§2023:14.9.4.4 GR3h, §2023:14.6.13.1.1", "NF\nEC-PROGRAM-NOT-FOUND           \n");

    /// <summary>A CALL's arguments by reference and by content, and its RETURNING item. The formal P occupies the argument A's storage (§2023:14.2.3 GR8); Q and H are records
    /// the activating element allocated and moved N and G into (GR9). SUBF shows them, <c>ABC 42 X7</c>, then moves into all three and its RETURNING item. Back in the caller
    /// A holds what SUBF stored, N and G are unchanged, and RV holds SUBF's result (§2023:14.9.4.4 GR4): <c>ZZZ 42 X7 123</c>.</summary>
    public static readonly CilWitnessProgram CallUsing = new("callusing", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. CALLFORMALS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC X(3) VALUE "ABC".
        01 N PIC 9(2) VALUE 42.
        01 G.
           05 G1 PIC X VALUE "X".
           05 G2 PIC 9 VALUE 7.
        01 RV PIC 9(3) VALUE 0.
        PROCEDURE DIVISION.
        MAIN-P.
            CALL "SUBF" USING BY REFERENCE A
                BY CONTENT N BY CONTENT G
                RETURNING RV.
            DISPLAY A " " N " " G1 G2 " " RV.
            STOP RUN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SUBF.
        DATA DIVISION.
        LINKAGE SECTION.
        01 P PIC X(3).
        01 Q PIC 9(2).
        01 H.
           05 H1 PIC X.
           05 H2 PIC 9.
        01 R PIC 9(3).
        PROCEDURE DIVISION USING P Q H RETURNING R.
        SUB-P.
            DISPLAY P " " Q " " H1 H2.
            MOVE "ZZZ" TO P.
            MOVE 9 TO Q.
            MOVE "Y" TO H1.
            MOVE 123 TO R.
            GOBACK.
        END PROGRAM SUBF.
        END PROGRAM CALLFORMALS.
        """), "§2023:14.2.3 GR8, GR9, §2023:14.9.4.4 GR4", "ABC 42 X7\nZZZ 42 X7 123\n");

    /// <summary>A program whose formal parameter is a group: its host entry class publishes the group's record struct (DESIGN-external-repository §6.2), one public auto-property
    /// per member. Run as the run unit's first program it is passed no argument and never refers to G; GOBACK ends the run unit (§2023:14.9.18.4 GR3), normally and with no
    /// output (§2023:14.9.42.4 GR4).</summary>
    public static readonly CilWitnessProgram PublishedGroup = new("pubgroup", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RPUBGROUP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 G.
           05 A PIC 9.
           05 B PIC X(2).
        PROCEDURE DIVISION USING G.
        MAIN-PARA.
            GOBACK.
        """), "§2023:14.9.18.4 GR3, §2023:14.9.42.4 GR4", "");

    /// <summary>The activated element's LINKAGE and LOCAL-STORAGE data and its RETURNING item. TWICE's formal X receives the literal 21 (§2023:14.2.3 GR9), TWICE adds 21
    /// to it in its RETURNING item, and the function's value is the temporary item that item describes (§2023:8.4.3.2.4 GR1), 42 at PIC 9(3): <c>042</c>. SUBR's
    /// LOCAL-STORAGE item is allocated and set to its initial state each time SUBR is activated (§2023:8.6.4), so each of the two CALLs shows <c>6</c>.</summary>
    public static readonly CilWitnessProgram LinkageFormals = new("linkformals", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. TWICE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC 9(2).
        01 R PIC 9(3).
        PROCEDURE DIVISION USING X RETURNING R.
        TWICE-P.
            MOVE X TO R.
            ADD 21 TO R.
            GOBACK.
        END FUNCTION TWICE.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. LINKF.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION TWICE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(3) VALUE 0.
        PROCEDURE DIVISION.
        MAIN-P.
            MOVE FUNCTION TWICE(21) TO N.
            DISPLAY N.
            CALL "SUBR".
            CALL "SUBR".
            STOP RUN.
        END PROGRAM LINKF.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SUBR.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 L PIC 9 VALUE 5.
        PROCEDURE DIVISION.
        SUBR-P.
            ADD 1 TO L.
            DISPLAY L.
            GOBACK.
        END PROGRAM SUBR.
        """), "§2023:14.2.3 GR9; §2023:8.4.3.2.4 GR1; §2023:8.6.4", "042\n6\n6\n");

    /// <summary>A RETURNING item of class alphanumeric, of a program and of a function: the value of each is in the activator's receiving item when the activation ends
    /// (§2023:14.9.4.4 GR4 and §2023:8.4.3.2.4 GR1), <c>PROG</c> and <c>FUNC</c>.</summary>
    public static readonly CilWitnessProgram LinkageReturning = new("linkreturning", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. WORD-OF.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC X(4).
        PROCEDURE DIVISION RETURNING R.
        WORD-P.
            MOVE "FUNC" TO R.
            GOBACK.
        END FUNCTION WORD-OF.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. LINKR.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION WORD-OF.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 W PIC X(4) VALUE SPACES.
        PROCEDURE DIVISION.
        MAIN-P.
            CALL "SUBX" RETURNING W.
            DISPLAY W.
            MOVE FUNCTION WORD-OF() TO W.
            DISPLAY W.
            STOP RUN.
        END PROGRAM LINKR.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SUBX.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC X(4).
        PROCEDURE DIVISION RETURNING R.
        SUBX-P.
            MOVE "PROG" TO R.
            GOBACK.
        END PROGRAM SUBX.
        """), "§2023:14.9.4.4 GR4; §2023:8.4.3.2.4 GR1", "PROG\nFUNC\n");

    /// <summary>A sequential file written and read back. OPEN OUTPUT and the WRITE complete successfully, I-O status 00 (§2023:9.1.13.2 GR1); the record read back is the
    /// record written, with status 00; the second READ finds no next logical record, so its AT END phrase runs with status 10 (§2023:9.1.13.4 GR1):
    /// <c>00</c>, <c>00</c>, <c>ABCDE00</c>, <c>EOF10</c>.</summary>
    public static readonly CilWitnessProgram SequentialFile = new("seqfile", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SEQFILE.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "seqfile.dat"
                ORGANIZATION SEQUENTIAL FILE STATUS IS FS.
        DATA DIVISION.
        FILE SECTION.
        FD F.
        01 FR PIC X(5).
        WORKING-STORAGE SECTION.
        01 FS PIC XX.
        PROCEDURE DIVISION.
        MAIN-PARA.
            OPEN OUTPUT F.
            DISPLAY FS.
            MOVE "ABCDE" TO FR.
            WRITE FR.
            DISPLAY FS.
            CLOSE F.
            OPEN INPUT F.
            READ F AT END DISPLAY "E".
            DISPLAY FR FS.
            READ F AT END DISPLAY "EOF" FS.
            CLOSE F.
            STOP RUN.
        """), "§2023:9.1.13.2 GR1, §2023:9.1.13.4 GR1", "00\n00\nABCDE00\nEOF10\n");

    /// <summary>An indexed file registered with an alternate record key. Three records are written in prime-key order 002, 001, 003 with alternate keys BB, CC, AA. START on the
    /// alternate key makes it the key of reference (§2023:14.9.41.4 GR16), and each READ NEXT then retrieves by that key's value in the file's collating sequence
    /// (§2023:14.9.30.4 GR21a): <c>003AA</c>, <c>002BB</c>, <c>001CC</c>.</summary>
    public static readonly CilWitnessProgram IndexedAlternateKey = new("idxalt", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. IDXALT.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT IX ASSIGN TO "idxalt.dat"
                ORGANIZATION INDEXED ACCESS MODE DYNAMIC
                RECORD KEY IS IK
                ALTERNATE RECORD KEY IS IA WITH DUPLICATES.
        DATA DIVISION.
        FILE SECTION.
        FD IX.
        01 IR.
            05 IK PIC X(3).
            05 IA PIC X(2).
        PROCEDURE DIVISION.
        MAIN-PARA.
            OPEN OUTPUT IX.
            MOVE "002" TO IK. MOVE "BB" TO IA. WRITE IR.
            MOVE "001" TO IK. MOVE "CC" TO IA. WRITE IR.
            MOVE "003" TO IK. MOVE "AA" TO IA. WRITE IR.
            CLOSE IX.
            OPEN INPUT IX.
            MOVE "AA" TO IA.
            START IX KEY IS NOT LESS THAN IA.
            READ IX NEXT. DISPLAY IR.
            READ IX NEXT. DISPLAY IR.
            READ IX NEXT. DISPLAY IR.
            CLOSE IX.
            STOP RUN.
        """), "§2023:14.9.41.4 GR16, §2023:14.9.30.4 GR21a", "003AA\n002BB\n001CC\n");

    /// <summary>A USE procedure for a file whose OPEN fails. OPEN INPUT of a file not described as optional whose physical file is not present is status 35
    /// (§2023:9.1.13.6 GR5); the procedure for the file runs when the condition occurs (§2023:14.9.49.4 GR6a), and control returns to the statement after the OPEN:
    /// <c>U35</c>, <c>A35</c>.</summary>
    public static readonly CilWitnessProgram FileUseProcedure = new("fileuse", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. FILEUSE.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT M ASSIGN TO "fileuse-absent.dat"
                FILE STATUS IS FM.
        DATA DIVISION.
        FILE SECTION.
        FD M.
        01 MR PIC X(4).
        WORKING-STORAGE SECTION.
        01 FM PIC XX.
        PROCEDURE DIVISION.
        DECLARATIVES.
        ME SECTION. USE AFTER STANDARD ERROR PROCEDURE ON M.
        ME-P.
            DISPLAY "U" FM.
        END DECLARATIVES.
        MAIN SECTION.
        MAIN-P.
            OPEN INPUT M.
            DISPLAY "A" FM.
            STOP RUN.
        """), "§2023:9.1.13.6 GR5, §2023:14.9.49.4 GR6a", "U35\nA35\n");

    /// <summary>A store through a level-66 RENAMES THROUGH alias. AL is an alphanumeric group item over A and B (§2023:13.18.45.4 GR2), so MOVE "HELLO" TO AL is a group move
    /// that fills the five positions A and B occupy (§2023:14.9.25.4 GR4): A holds <c>HE</c> and B <c>LLO</c>: <c>HE/LLO</c>.</summary>
    public static readonly CilWitnessProgram RenamesStore = new("renstore", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RENSTORE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 R.
            05 A PIC X(2).
            05 B PIC X(3).
        66 AL RENAMES A THRU B.
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE "HELLO" TO AL.
            DISPLAY A "/" B.
            STOP RUN.
        """), "§2023:13.18.45.4 GR2, §2023:14.9.25.4 GR4", "HE/LLO\n");
    // ── VALIDATE: the nodes of the InitializeAndValidate family ─────────────────────────────────────────────────────────────

    /// <summary>VALIDATE's stages (§2023:14.9.50.4). REC "12ABC": A is valid on format and B is no 88-level INVALID value, so no internal indicator is set (GR5) and no
    /// condition is raised; stage two moves B to its DESTINATION OUT-B (§2023:13.18.18.4 GR1, GR2), so OUTS is <c>**ABC</c>, and the last exception status indicates no exception, which
    /// EXCEPTION-STATUS returns as 31 spaces (§2023:15.33.3 RV1). REC "1AXYZ": A "1A" is invalid on format and B "XYZ" invalid on content (the VALUE ... IS INVALID entry, a format 5 entry, takes
    /// effect at content validation, §2023:13.18.63.4 GR25); stage two still moves "XYZ" to OUT-B (GR6 b runs whatever the indicators hold); stage five sets EC-VALIDATE-FORMAT and then EC-VALIDATE-CONTENT (GR6 e), so the
    /// last exception status is EC-VALIDATE-CONTENT, left-justified in 31 positions (§2023:15.33.3 RV1); EC-VALIDATE is no fatal exception, and the run continues.</summary>
    public static readonly CilWitnessProgram ValidateConditions = new("valec", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. VALEC.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 REC.
           05 A PIC 99.
           05 B PIC X(3) DESTINATION OUT-B.
              88 VALUE "XYZ" IS INVALID.
        01 OUTS.
           05 OUT-A PIC XX.
           05 OUT-B PIC X(3).
        PROCEDURE DIVISION.
        MAIN-PARA.
            >>TURN EC-VALIDATE CHECKING ON
            MOVE "12ABC" TO REC
            MOVE ALL "*" TO OUTS
            VALIDATE REC
            DISPLAY OUTS " [" FUNCTION EXCEPTION-STATUS "]"
            MOVE "1AXYZ" TO REC
            VALIDATE REC
            DISPLAY OUTS " [" FUNCTION EXCEPTION-STATUS "]"
            STOP RUN.
        """), "§2023:14.9.50.4 GR5, GR6, §2023:15.33.3 RV1",
        "**ABC [                               ]\n**XYZ [EC-VALIDATE-CONTENT            ]\n");

    /// <summary>VALIDATE-STATUS (§2023:13.18.62.4), at stage five in data-division order (§2023:14.9.50.4 GR6 e); the conformance case pb5577-validate-status-stages works each
    /// value. Run 1 (N = 2): A "1A" is invalid on format, so MA's ERROR clause takes effect (GR2 a, GR4) <c>A BAD</c>; B "XYZ" is invalid on content (the VALUE ... IS INVALID
    /// entry), so MB's ON FORMAT clause does not take effect and its ON CONTENT clause does (GR2 b, GR5) <c>B CON</c>; T(2) "X" is invalid on format, MT(2) is ERR-MARK <c>E</c>
    /// and MT(1), MT(3) are initialized to spaces (GR6), MT2 is <c>2</c>; U(1), U(2) are valid (GR3 b, <c>V</c>), and U(3), beyond N = 2, is not processed, so MU(3) is
    /// initialized (GR7); MR names REC, invalid on the kinds its subordinates are (GR6 e), <c>R</c>. Run 2 (N = 3): everything is valid but U(2) "X": MA is <c>A OK</c> (GR3 a),
    /// MB, MT, MT2 are initialized, MU(2) is initialized and MU(1), MU(3) are <c>V</c>, MR is <c>R</c>. Run 3, VALIDATE A: only MA, whose FOR names A, changes (GR6). Run 4,
    /// VALIDATE T(2): T(1) and T(3) are no elements of the operand, so MT(1) and MT(3) are unchanged, as MR is (GR6).</summary>
    public static readonly CilWitnessProgram ValidateStatus = new("valstat", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. VALSTAT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 ERR-MARK CONSTANT AS "E".
        01 R-TEXT PIC X VALUE "R".
        01 N PIC 9.
        01 REC.
           05 A PIC 99.
           05 B PIC X(3).
              88 VALUE "XYZ" IS INVALID.
           05 T PIC 9 OCCURS 3.
           05 U PIC 9 OCCURS 1 TO 3 DEPENDING ON N.
        01 MSGS.
           05 MA PIC X(5) VALIDATE-STATUS "A BAD" WHEN ERROR FOR A
                          VAL-STATUS IS "A OK" NO ERROR FOR A.
           05 MB PIC X(5) VALIDATE-STATUS "B FMT" WHEN ERROR ON FORMAT
                            FOR B
                          VALIDATE-STATUS "B CON" WHEN ERROR ON CONTENT
                            FOR B.
           05 MT PIC X OCCURS 3 VALIDATE-STATUS ERR-MARK WHEN ERROR
                          FOR T.
           05 MT2 PIC X VALIDATE-STATUS "2" WHEN ERROR FOR T(2).
           05 MU PIC X OCCURS 3 VALIDATE-STATUS "V" WHEN NO ERROR
                          ON FORMAT CONTENT RELATION FOR U.
           05 MR PIC X VALIDATE-STATUS R-TEXT WHEN ERROR
                          FOR REC.
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE 3 TO N
            MOVE "1AXYZ1X3123" TO REC
            MOVE 2 TO N
            MOVE ALL "*" TO MSGS
            VALIDATE REC
            DISPLAY "[" MSGS "]"
            MOVE 3 TO N
            MOVE "12ABC1231X3" TO REC
            MOVE ALL "*" TO MSGS
            VALIDATE REC
            DISPLAY "[" MSGS "]"
            MOVE "1AXYZ1X3123" TO REC
            MOVE ALL "*" TO MSGS
            VALIDATE A
            DISPLAY "[" MSGS "]"
            MOVE ALL "*" TO MSGS
            VALIDATE T (2)
            DISPLAY "[" MSGS "]"
            STOP RUN.
        """), "§2023:13.18.62.4 GR2-GR8, §2023:14.9.50.4 GR6",
        "[A BADB CON E 2VV R]\n[A OK          V VR]\n[A BAD*************]\n[***********E*2****]\n");

    // ── Pattern tests, switch expressions and increments: the IL emitter's SwitchExpr, IsPattern and PostIncrement ────────────────────────────────────────────

    /// <summary>A table's VALUE runs as a switch expression over the occurrence number (OccurrenceRunEmit). T's two FROM phrases (§2023:13.18.63.4 GR12, GR13): 5 reused
    /// from T(1) to T(2), then 7 and 8 reused in turn from T(3) to T(7): <c>5578787</c> (a relational arm <c>&lt;= 2</c>, then the second run's phase, a constant arm over the
    /// remainder). D is a dynamic-capacity table: its initial capacity is the minimum 1 raised to the TO phrase's largest subscript-2, 5, which lies inside [1, 9]
    /// (§2023:13.18.63.4 GR16a); "A" and "B" fill D(1) and D(2), "C" fills D(3) to D(5) (GR12, GR13), each run an arm <c>&gt;= first and &lt;= last</c>: <c>ABCCC.</c></summary>
    public static readonly CilWitnessProgram SwitchExpressions = new("swexpr", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SWEXPR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TG.
            05 T PIC 9 OCCURS 7
                 VALUES ARE 5 FROM (1) TO (2) 7 8 FROM (3) TO (7).
        01 DG.
            05 D PIC X OCCURS DYNAMIC CAPACITY IN DC FROM 1 TO 9
                 VALUES ARE "A" "B" FROM (1) TO (2) "C" FROM (3) TO (5).
        01 I PIC 9.
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY TG
            PERFORM VARYING I FROM 1 BY 1 UNTIL I > DC
                DISPLAY D (I) WITH NO ADVANCING
            END-PERFORM
            DISPLAY "."
            STOP RUN.
        """), "§2023:13.18.63.4 GR12, GR13, GR16a", "5578787\nABCCC.\n");

    /// <summary>A format 4 declarative's selection is a type pattern test, <c>__obj is PA or __FACTORY_PA</c> (DeclarativeDispatchEmitter's object dispatch). RAISE OC: PC's declarative is
    /// the one whose class the object is an instance of (§2023:14.9.49.4 GR14a): <c>C</c>. RAISE OB: OB is an instance of PB, a subclass of PA, so PA's declarative runs, and
    /// EXCEPTION-OBJECT is OB, not OA: <c>A-OF-B</c>. RAISE OA: <c>A-OF-A</c>. Each declarative completes normally, so execution continues with the statement after its RAISE
    /// (§2023:14.6.13.1.5): <c>END</c>.</summary>
    public static readonly CilWitnessProgram TypePatterns = new("ispat", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ISPAT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS PA
            CLASS PB
            CLASS PC.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 OA USAGE OBJECT REFERENCE PA.
        01 OB USAGE OBJECT REFERENCE PB.
        01 OC USAGE OBJECT REFERENCE PC.
        PROCEDURE DIVISION.
        DECLARATIVES.
        DA SECTION.
            USE AFTER EXCEPTION OBJECT PA.
        DA-P.
            IF EXCEPTION-OBJECT = OA
                DISPLAY "A-OF-A"
            ELSE
                DISPLAY "A-OF-B"
            END-IF.
        DC SECTION.
            USE AFTER EXCEPTION OBJECT PC.
        DC-P.
            DISPLAY "C".
        END DECLARATIVES.
        MAIN SECTION.
        MAIN-P.
            INVOKE PA "NEW" RETURNING OA
            INVOKE PB "NEW" RETURNING OB
            INVOKE PC "NEW" RETURNING OC
            RAISE OC
            RAISE OB
            RAISE OA
            DISPLAY "END"
            STOP RUN.
        END PROGRAM ISPAT.

        IDENTIFICATION DIVISION.
        CLASS-ID. PA INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS PA.

        IDENTIFICATION DIVISION.
        CLASS-ID. PB INHERITS FROM PA.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS PA.
        END CLASS PB.

        IDENTIFICATION DIVISION.
        CLASS-ID. PC INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS PC.
        """), "§2023:14.9.49.4 GR14a, §2023:14.6.13.1.5", "C\nA-OF-B\nA-OF-A\nEND\n");

    /// <summary>The fatal size error's message reads the statement's name back through a property pattern, <c>LastStatement is { } __szs</c> (ConditionRaiseEmitter), here null, so the
    /// test is false and no name follows. ADD 5 TO N forms 13, further from zero than N's one digit permits: EC-SIZE-TRUNCATION (§2023:14.7.5), whose checking is on, with no
    /// SIZE ERROR phrase and no declarative; it is fatal (§2023:14.6.13.1.6, Table 13), so the run unit terminates abnormally (§2023:14.6.13.1.3 GR7) after <c>BEFORE</c>,
    /// with DOC-A.1-70's message and exit status 1.</summary>
    public static readonly CilWitnessProgram PropertyPatternFatal = new("szfatal", 2023, Fixed(">>TURN EC-SIZE CHECKING ON\n") + Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SZFATAL.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9 VALUE 8.
        PROCEDURE DIVISION.
        MAIN-P.
            DISPLAY "BEFORE"
            ADD 5 TO N
            DISPLAY "NOT REACHED"
            STOP RUN.
        """), "§2023:14.7.5, §2023:14.6.13.1.3 GR7 (DOC-A.1-70)", "BEFORE\n", ExitCode: 1)
    {
        Stderr = "abnormal run-unit termination: EC-SIZE-TRUNCATION (fatal): size error and not resumed (ISO §2023:14.7.5; §2023:14.6.13.1.3 GR5/GR7)\n   at szfatal.cob(11,12) in program SZFATAL\n",
    };

    /// <summary>VALIDATE steps through T's occurrences with a captured counter, <c>__val0++</c> on a field of the closure environment whose lambda evaluates the WHEN condition.
    /// Each occurrence is processed independently (§2023:14.9.50.4 GR7b), and its content validation entry's WHEN condition is evaluated (§2023:13.18.63.4 GR27), which
    /// activates TRACE when the condition references it (§2023:8.4.3.2.4 GR1): <c>CHECK X</c> once for each of the three occurrences. "Q" is in the entry's set, so nothing is
    /// raised, and the run continues: <c>DONE</c>.</summary>
    public static readonly CilWitnessProgram CapturedIncrement = new("postinc", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. TRACE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 TAG PIC X.
        01 RES PIC 9.
        PROCEDURE DIVISION USING TAG RETURNING RES.
            DISPLAY "CHECK " TAG
            MOVE 1 TO RES
            GOBACK.
        END FUNCTION TRACE.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. POSTINC.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION TRACE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 G.
            05 T OCCURS 3.
                10 X PIC X VALUE "Q".
                    88 VALUE "Q" VALID WHEN FUNCTION TRACE("X") = 1.
        PROCEDURE DIVISION.
        MAIN-P.
            VALIDATE G
            DISPLAY "DONE"
            STOP RUN.
        END PROGRAM POSTINC.
        """), "§2023:14.9.50.4 GR7b, §2023:13.18.63.4 GR27, §2023:8.4.3.2.4 GR1", "CHECK X\nCHECK X\nCHECK X\nDONE\n");

    /// <summary>A guarded record step is a record struct built with an object initializer, <c>new RecordStep(…) { Guard = … }</c>, whose constructor's trailing argument is left
    /// out (rule B20): its parameter's default is pushed. FORMAT CHARACTER NUMERIC DATA formats the record's elementary entries (§2002:13.16.22.3 GR3), F-ITEM occurring N
    /// times (§2002:13.16.36.3 GR7). The WRITE writes SZ's 7 bytes (§2002:13.16.41.3 GR13a): "ABC" and two binary items. The READ, made with N and SZ zero, sets SZ to the 7
    /// bytes read (GR15), and with N 2 again the record shows what was written: <c>ABC -0007 +0012 07</c>.</summary>
    public static readonly CilWitnessProgram FormatGuardedStep = new("fmtodo", 2002, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. FMTODO.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "fmtodo.dat" ORGANIZATION IS SEQUENTIAL.
        DATA DIVISION.
        FILE SECTION.
        FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
                DEPENDING ON SZ
            FORMAT CHARACTER NUMERIC DATA.
        01 F-REC.
            05 F-TAG PIC X(3).
            05 F-ITEM PIC S9(4) COMP OCCURS 0 TO 3 TIMES DEPENDING ON N.
        WORKING-STORAGE SECTION.
        01 N PIC 9.
        01 SZ PIC 99.
        PROCEDURE DIVISION.
        MAIN-P.
            OPEN OUTPUT F
            MOVE 2 TO N
            MOVE "ABC" TO F-TAG
            MOVE -7 TO F-ITEM (1)
            MOVE 12 TO F-ITEM (2)
            MOVE 7 TO SZ
            WRITE F-REC
            CLOSE F
            MOVE 0 TO N
            MOVE 0 TO SZ
            INITIALIZE F-REC
            OPEN INPUT F
            READ F
            CLOSE F
            MOVE 2 TO N
            DISPLAY F-TAG " " F-ITEM (1) " " F-ITEM (2) " " SZ
            STOP RUN.
        """), "§2002:13.16.22.3 GR3, §2002:13.16.36.3 GR7, §2002:13.16.41.3 GR13a, GR15", "ABC -0007 +0012 07\n");

    /// <summary>An unsigned 16-byte COMP-5 item's initial value past the long range is <c>Int128.Parse</c> of its digits, converted to its <c>UInt128</c> carrier by
    /// <c>Int128</c>'s explicit operator (the type that declares it). VALUE takes effect before the first statement (§2023:13.18.63.4 GR4c); DISPLAY shows the container's
    /// 39 digits (DOC-A.1-56 (a)): <c>000000000000000009999999999999999999999</c>; ADD 1 makes it 10^22 (§2023:14.9.2.4 GR1): <c>000000000000000010000000000000000000000</c>.</summary>
    public static readonly CilWitnessProgram UnsignedWideSeed = new("u128seed", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. U128SEED.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 U PIC 9(31) COMP-5 VALUE 9999999999999999999999.
        PROCEDURE DIVISION.
        MAIN-P.
            DISPLAY U
            ADD 1 TO U
            DISPLAY U
            STOP RUN.
        """), "§2023:13.18.63.4 GR4c, §2023:14.9.2.4 GR1 (DOC-A.1-56)",
        "000000000000000009999999999999999999999\n000000000000000010000000000000000000000\n");

    // ── SORT and MERGE: the nodes of the SortAndMerge family ───────────────────────────────────────────────────────────────

    /// <summary>The format 2 SORT of a table. "3C1A5E2B4D" in E's five elements, sorted ASCENDING KEY K: the elements are compared by their keys under the relation
    /// condition rules (§2023:14.9.40.4 GR19), a numeric key by its value, and placed back in the table (GR24): <c>1A2B3C4D5E</c>. DESCENDING KEY N orders by the
    /// alphanumeric N in the native collating sequence, E highest: <c>5E4D3C2B1A</c>. DT's keys 2, 1, 2, 1 with WITH DUPLICATES IN ORDER keep the elements of equal key in
    /// their order before the sort (GR3c): <c>1Y1W2X2Z</c>. SORT WE ASCENDING names no key, so each element is its own key (GR23): "DBEAC" becomes <c>ABCDE</c>.</summary>
    public static readonly CilWitnessProgram TableSort = new("tabsort", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. TABSORT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 T.
            05 E OCCURS 5.
                10 K PIC 9.
                10 N PIC X.
        01 D.
            05 DT OCCURS 4.
                10 DK PIC 9.
                10 DN PIC X.
        01 WT.
            05 WE PIC X OCCURS 5.
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE "3C1A5E2B4D" TO T.
            SORT E ASCENDING KEY K.
            DISPLAY T.
            SORT E DESCENDING KEY N.
            DISPLAY T.
            MOVE "2X1Y2Z1W" TO D.
            SORT DT ASCENDING KEY DK WITH DUPLICATES IN ORDER.
            DISPLAY D.
            MOVE "DBEAC" TO WT.
            SORT WE ASCENDING.
            DISPLAY WT.
            STOP RUN.
        """), "§2023:14.9.40.4 GR3, GR19, GR23, GR24", "1A2B3C4D5E\n5E4D3C2B1A\n1Y1W2X2Z\nABCDE\n");

    // ── Generated names: constructs whose lowerings meet in one function (DESIGN-emit-tree.md §4, "Generated names"; checker rule B22) ──────────────────────────────────

    /// <summary>A PERFORM TIMES and two table SORTs in one paragraph. The inline PERFORM runs its statements twice (§2023:14.9.28.4 GR9): <c>312</c>, <c>312</c>. SORT E OF T
    /// and SORT F OF S name no key, so each element is its own key (§2023:14.9.40.4 GR23), the lower value at the lower occurrence (GR19a), placed back in the table (GR24): T
    /// is <c>123</c>, and R, which S redefines, <c>456</c>. The PERFORM's count and the shared-area SORT's count were both <c>__n</c> at one number, one C# variable declared
    /// twice in the paragraph (CS0128).</summary>
    public static readonly CilWitnessProgram NamesTimesAndTableSorts = new("nmtimsort", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NMTIMSORT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 T.
            05 E OCCURS 3 PIC 9.
        01 R PIC X(3).
        01 S REDEFINES R.
            05 F OCCURS 3 PIC 9.
        PROCEDURE DIVISION.
        P0.
            MOVE "312" TO T.
            MOVE "645" TO R.
            PERFORM 2 TIMES
                DISPLAY T
            END-PERFORM.
            SORT E OF T ASCENDING.
            SORT F OF S ASCENDING.
            DISPLAY T " " R.
            STOP RUN.
        """), "§2023:14.9.28.4 GR9, §2023:14.9.40.4 GR19a, GR23, GR24", "312\n312\n123 456\n");

    /// <summary>A CALL ON EXCEPTION and a table SORT on a key that redefines another, in one paragraph. NOSUCHPROGRAM cannot be located, an EC-PROGRAM condition, so control
    /// passes to the ON EXCEPTION phrase (§2023:14.9.4.4 GR3h.1): <c>NO PROGRAM</c>. The SORT orders E's elements by the alphanumeric K2, the lower value at the lower occurrence
    /// (§2023:14.9.40.4 GR19a), and places them back in T (GR24): <c>123</c>. The CALL's caught exception and the SORT's key-window copy were both <c>__cp0</c>, the copy in
    /// the scope of the catch variable (CS0136).</summary>
    public static readonly CilWitnessProgram NamesCallAndTableSort = new("nmcallsort", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NMCALLSORT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 T.
            05 E OCCURS 3.
                10 K1 PIC 9.
                10 K2 REDEFINES K1 PIC X.
        PROCEDURE DIVISION.
        P0.
            MOVE "312" TO T.
            CALL "NOSUCHPROGRAM" ON EXCEPTION DISPLAY "NO PROGRAM"
            END-CALL.
            SORT E OF T ASCENDING K2.
            DISPLAY T.
            STOP RUN.
        """), "§2023:14.9.4.4 GR3h.1, §2023:14.9.40.4 GR19a, GR24", "NO PROGRAM\n123\n");

    /// <summary>A VALIDATE of a table whose VARYING counter subscripts a DESTINATION, with checking on. K is 1, 2 and 3 for the three occurrences (§2023:13.18.64.4 GR3a, GR3b).
    /// AMT(2) holds "X", invalid on format, so its default value is used (§2023:13.18.17.4 GR1a), the zero an implicit INITIALIZE supplies (GR3); stage two moves each AMT to
    /// OUT-T(K) (§2023:14.9.50.4 GR6b): OUT-G is <c>103000000</c>. EC-VALIDATE-FORMAT is not fatal, so the run continues. D0 and D1 take the numbers that bring K's counter to
    /// the number the stage-five kinds took: the two were both <c>__vk14</c>, one in the scope of the other (CS0136).</summary>
    public static readonly CilWitnessProgram NamesValidateVarying = new("nmvalvary", 2023, Fixed("""
        >>TURN EC-ALL CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NMVALVARY.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 D0.
            05 DR0 OCCURS 2 VARYING DK0.
                10 DA0 PIC 9.
        01 D1.
            05 DR1 OCCURS 2 VARYING DK1.
                10 DA1 PIC 9.
        01 STEP-W PIC 9 VALUE 1.
        01 REC.
            05 ROW OCCURS 3 VARYING K FROM STEP-W BY STEP-W.
                10 AMT PIC 9 DESTINATION OUT-T(K).
        01 OUT-G.
            05 OUT-T PIC 9 OCCURS 9.
        PROCEDURE DIVISION.
        P0.
            MOVE ALL "0" TO OUT-G.
            MOVE "1X3" TO REC.
            VALIDATE REC.
            DISPLAY OUT-G.
            STOP RUN.
        """), "§2023:13.18.64.4 GR3a, GR3b, §2023:13.18.17.4 GR1a, GR3, §2023:14.9.50.4 GR6b", "103000000\n");

    /// <summary>A SORT with an input and an output procedure. The input procedure releases "3CCC", "1AAA", "2BBB" (§2023:14.9.32.4 GR2); the sort orders them DESCENDING KEY SK
    /// (§2023:14.9.40.4 GR2), and the output procedure returns each in that order (§2023:14.9.34.4 GR3), displaying it, until the at end condition, which moves 1 to EOF: <c>3CCC</c>,
    /// <c>2BBB</c>, <c>1AAA</c>. Control then passes to the statement after the SORT (§2023:14.9.40.4 GR14): <c>DONE</c>.</summary>
    public static readonly CilWitnessProgram SortProcedures = new("srtproc", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SRTPROC.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT SF ASSIGN TO "srtproc.wrk".
        DATA DIVISION.
        FILE SECTION.
        SD SF.
        01 SR.
            05 SK PIC 9.
            05 SN PIC X(3).
        WORKING-STORAGE SECTION.
        01 I PIC 9.
        01 SRC PIC X(12) VALUE "3CCC1AAA2BBB".
        01 SRC-T REDEFINES SRC.
            05 SE PIC X(4) OCCURS 3.
        01 EOF PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        MAIN SECTION.
        M1.
            SORT SF DESCENDING KEY SK
                INPUT PROCEDURE IS IN-P
                OUTPUT PROCEDURE IS OUT-P.
            DISPLAY "DONE".
            STOP RUN.
        IN-P SECTION.
        I1.
            PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
                MOVE SE (I) TO SR
                RELEASE SR
            END-PERFORM.
        OUT-P SECTION.
        O1.
            PERFORM VARYING I FROM 1 BY 1 UNTIL EOF = 1
                RETURN SF
                    AT END MOVE 1 TO EOF
                END-RETURN
                IF EOF = 0
                    DISPLAY SR
                END-IF
            END-PERFORM.
        """), "§2023:14.9.32.4 GR2, §2023:14.9.40.4 GR2, GR14, §2023:14.9.34.4 GR3", "3CCC\n2BBB\n1AAA\nDONE\n");

    /// <summary>SORT USING and GIVING, then MERGE. IN1 holds "3CCC", "1AAA" and IN2 "2BBB". The SORT transfers both files' records (§2023:14.9.40.4 GR12) and writes them in
    /// ASCENDING KEY SK order on OUTF, which it then closes (GR15): the CLOSE leaves OUTF's status <c>00</c> (§2023:9.1.13.2 GR1), and OUTF reads back <c>1AAA</c>, <c>2BBB</c>,
    /// <c>3CCC</c> and then the at end condition, status 10 (§2023:9.1.13.4 GR1). IN1 and IN2 are each in DESCENDING SK order, so MERGE DESCENDING KEY SK writes the merged records (§2023:14.9.24.4
    /// GR3, GR12): <c>3CCC</c>, <c>2BBB</c>, <c>1AAA</c>.</summary>
    public static readonly CilWitnessProgram SortUsingGiving = new("srtuse", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SRTUSE.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT IN1 ASSIGN TO "srtuse1.dat".
            SELECT IN2 ASSIGN TO "srtuse2.dat".
            SELECT OUTF ASSIGN TO "srtuse3.dat" FILE STATUS IS FS3.
            SELECT SF ASSIGN TO "srtuse.wrk".
        DATA DIVISION.
        FILE SECTION.
        FD IN1.
        01 R1 PIC X(4).
        FD IN2.
        01 R2 PIC X(4).
        FD OUTF.
        01 R3 PIC X(4).
        SD SF.
        01 SR.
            05 SK PIC 9.
            05 SN PIC X(3).
        WORKING-STORAGE SECTION.
        01 FS3 PIC XX.
        PROCEDURE DIVISION.
        MAIN-PARA.
            OPEN OUTPUT IN1.
            MOVE "3CCC" TO R1. WRITE R1.
            MOVE "1AAA" TO R1. WRITE R1.
            CLOSE IN1.
            OPEN OUTPUT IN2.
            MOVE "2BBB" TO R2. WRITE R2.
            CLOSE IN2.
            SORT SF ASCENDING KEY SK USING IN1 IN2 GIVING OUTF.
            DISPLAY "S" FS3.
            PERFORM SHOW-OUT.
            MERGE SF DESCENDING KEY SK USING IN2 IN1 GIVING OUTF.
            DISPLAY "M" FS3.
            PERFORM SHOW-OUT.
            STOP RUN.
        SHOW-OUT.
            OPEN INPUT OUTF.
            READ OUTF. DISPLAY R3.
            READ OUTF. DISPLAY R3.
            READ OUTF. DISPLAY R3.
            READ OUTF AT END DISPLAY "EOF" FS3.
            CLOSE OUTF.
        """), "§2023:14.9.40.4 GR12, GR15, §2023:14.9.24.4 GR3, GR12, §2023:9.1.13.2 GR1",
        "S00\n1AAA\n2BBB\n3CCC\nEOF10\nM00\n3CCC\n2BBB\n1AAA\nEOF10\n");

    /// <summary>ooforms: classes, an interface and the INVOKE forms (kb/Work PB7251 wave D6). ACCT "NEW" makes an instance whose BAL is 0; DEPOSIT 10 adds 10 and BALANCE
    /// returns 10 into N (§2023:14.9.23.4 GR8): <c>A 00010</c>. A SAVINGS object's DEPOSIT overrides ACCT's: it adds 1 to its formal, which the argument N is (no phrase on
    /// either side: BY REFERENCE, §2023:14.9.23.4 GR6a), then INVOKE SUPER "DEPOSIT" runs ACCT's method on the same object (§2023:8.4.3.8.4 GR1), so N is 11 and BAL 11:
    /// <c>N 00011</c>. Through the ACCT reference A the object is still a SAVINGS object, so its own DEPOSIT runs (§2023:14.9.23.4 GR7b, 9.3.6): N 12, BAL 23. Through the
    /// universal reference U the method is located at run time (GR7b, the conformance of GR7c holds): <c>U 00023</c>. Through the interface reference I and the class reference
    /// A, SHOW is ACCT's, inherited, and its INVOKE SELF "DESCRIBE" runs the object's own DESCRIBE: <c>SAVINGS</c> twice. STOP RUN, a normal termination.</summary>
    public static readonly CilWitnessProgram OoForms = new("ooforms", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OOFORMS.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS ACCT
            CLASS SAVINGS
            INTERFACE SHOWABLE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A USAGE OBJECT REFERENCE ACCT.
        01 S USAGE OBJECT REFERENCE SAVINGS.
        01 U USAGE OBJECT REFERENCE.
        01 I USAGE OBJECT REFERENCE SHOWABLE.
        01 N PIC 9(5).
        PROCEDURE DIVISION.
        MAIN-PARA.
            INVOKE ACCT "NEW" RETURNING A.
            MOVE 10 TO N.
            INVOKE A "DEPOSIT" USING N.
            INVOKE A "BALANCE" RETURNING N.
            DISPLAY "A " N.
            INVOKE SAVINGS "NEW" RETURNING S.
            MOVE 10 TO N.
            INVOKE S "DEPOSIT" USING N.
            DISPLAY "N " N.
            SET A TO S.
            INVOKE A "DEPOSIT" USING N.
            SET U TO S.
            INVOKE U "BALANCE" RETURNING N.
            DISPLAY "U " N.
            SET I TO S.
            INVOKE I "SHOW".
            INVOKE A "SHOW".
            STOP RUN.
        END PROGRAM OOFORMS.

        IDENTIFICATION DIVISION.
        INTERFACE-ID. SHOWABLE.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
        END METHOD SHOW.
        END INTERFACE SHOWABLE.

        IDENTIFICATION DIVISION.
        CLASS-ID. ACCT INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE
            INTERFACE SHOWABLE.
        IDENTIFICATION DIVISION.
        OBJECT. IMPLEMENTS SHOWABLE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 BAL PIC 9(5) VALUE 0.
        PROCEDURE DIVISION.
        METHOD-ID. DEPOSIT.
        DATA DIVISION.
        LINKAGE SECTION.
        01 AMT PIC 9(5).
        PROCEDURE DIVISION USING AMT.
            ADD AMT TO BAL.
        END METHOD DEPOSIT.
        METHOD-ID. BALANCE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9(5).
        PROCEDURE DIVISION RETURNING R.
            MOVE BAL TO R.
        END METHOD BALANCE.
        METHOD-ID. DESCRIBE.
        PROCEDURE DIVISION.
            DISPLAY "ACCT".
        END METHOD DESCRIBE.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
            INVOKE SELF "DESCRIBE".
        END METHOD SHOW.
        END OBJECT.
        END CLASS ACCT.

        IDENTIFICATION DIVISION.
        CLASS-ID. SAVINGS INHERITS FROM ACCT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS ACCT.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. DEPOSIT OVERRIDE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 AMT PIC 9(5).
        PROCEDURE DIVISION USING AMT.
            ADD 1 TO AMT.
            INVOKE SUPER "DEPOSIT" USING AMT.
        END METHOD DEPOSIT.
        METHOD-ID. DESCRIBE OVERRIDE.
        PROCEDURE DIVISION.
            DISPLAY "SAVINGS".
        END METHOD DESCRIBE.
        END OBJECT.
        END CLASS SAVINGS.
        """), "§2023:14.9.23.4 GR6, GR7, GR8, §2023:8.4.3.8.4 GR1",
        "A 00010\nN 00011\nU 00023\nSAVINGS\nSAVINGS\n");

    /// <summary>A report (REPORT SECTION and the report writer statements) whose engine, groups, presence probe, compose methods and SUM registration the IL emitters
    /// build. INITIATE sets LINE-COUNTER to zero and PAGE-COUNTER to 1 (§2023:14.9.21.4 GR1). The report has no PAGE clause, so each group's first relative line is
    /// LINE-COUNTER + integer-2 (§2023:13.18.35.4 GR5c) and each later one LINE-COUNTER + integer-2 (GR7b), LINE-COUNTER then holding that line's number (GR1, GR6).
    /// With X = 5 the detail's second line is absent, as though omitted (§2023:13.18.41.4 GR2b), so LINE-COUNTER is 1; with X = 6 both lines print, 2 and 3; with X = 7
    /// one, 4. TERMINATE prints the FINAL control footing (§2023:14.9.46.4 GR3b) two lines on, 6. PAGE-COUNTER never moves (no page advance in an unpaged report).
    /// LINE-COUNTER and PAGE-COUNTER display in their implementor-defined ten digits (§2023:8.4.3.15.4 GR1, docs/conformance).</summary>
    public static readonly CilWitnessProgram ReportCounters = new("rptcounters", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RPTCTR.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT PRT ASSIGN TO "rptctr.txt".
        DATA DIVISION.
        FILE SECTION.
        FD  PRT REPORT IS R.
        WORKING-STORAGE SECTION.
        01  X PIC 9 VALUE 5.
        REPORT SECTION.
        RD  R CONTROL IS FINAL.
        01  D1 TYPE DETAIL.
            03  LINE PLUS 1.
                05  COLUMN 1 PIC X(3) VALUE "ABC".
            03  LINE PLUS 1 PRESENT WHEN X = 6.
                05  COLUMN 1 PIC X(3) VALUE "DEF".
        01  TYPE CONTROL FOOTING FINAL.
            03  S1 PIC 9(3) SUM X.
            03  LINE PLUS 2.
                05  COLUMN 1 PIC X(5) VALUE "TOTAL".
        PROCEDURE DIVISION.
        MAIN-PARA.
            OPEN OUTPUT PRT.
            INITIATE R.
            DISPLAY LINE-COUNTER OF R " " PAGE-COUNTER OF R.
            GENERATE D1.
            DISPLAY LINE-COUNTER OF R.
            ADD 1 TO X.
            GENERATE D1.
            DISPLAY LINE-COUNTER OF R.
            ADD 1 TO X.
            GENERATE D1.
            DISPLAY LINE-COUNTER OF R.
            TERMINATE R.
            DISPLAY LINE-COUNTER OF R " " PAGE-COUNTER OF R.
            CLOSE PRT.
            STOP RUN.
        """), "§2023:14.9.21.4 GR1, §2023:13.18.35.4 GR5c, GR6, GR7b, §2023:13.18.41.4 GR2b, §2023:14.9.46.4 GR3b",
        "0000000000 0000000001\n0000000001\n0000000003\n0000000004\n0000000006 0000000001\n");

    /// <summary>A report whose printable items take their values by SOURCE and SUM. A SOURCE identifier without ROUNDED is the sending operand of an implicit MOVE into the
    /// printable item (§2023:13.18.53.4 GR1, GR3): NAM's characters fill PIC X(4) ("AB  ", then "CDEF"), and AMT edits into ZZ9.99- (12.50 as " 12.50 ", -3.25 as
    /// "  3.25-": zero suppression and the trailing minus of §2023:13.18.40.5). The SUM counter adds AMT at each GENERATE of the detail (§2023:13.18.54.4 GR3, GR7c.1),
    /// 12.50 + -3.25 = 9.25, and at TERMINATE's FINAL control footing it is moved into its printable item ZZZ9.99- (GR4) as "   9.25 ". Each line holds its items at
    /// their columns, unprinted positions spaces; how a printed line is represented on the medium is the implementor's, and this implementation writes each line
    /// through its last nonspace character, ended by a newline (the C# back end's form, which the CIL back ends match).</summary>
    public static readonly CilWitnessProgram ReportSourceAndSum = new("rptsource", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RPTSRC.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT PRT ASSIGN TO "rptsource.txt".
        DATA DIVISION.
        FILE SECTION.
        FD  PRT REPORT IS R.
        WORKING-STORAGE SECTION.
        01  AMT PIC S9(3)V99 VALUE 12.50.
        01  NAM PIC X(4) VALUE "AB".
        REPORT SECTION.
        RD  R CONTROL IS FINAL.
        01  D1 TYPE DETAIL LINE PLUS 1.
            05  COLUMN 1 PIC X(4) SOURCE NAM.
            05  COLUMN 6 PIC ZZ9.99- SOURCE AMT.
        01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
            05  COLUMN 6 PIC ZZZ9.99- SUM AMT.
        PROCEDURE DIVISION.
        MAIN-PARA.
            OPEN OUTPUT PRT.
            INITIATE R.
            GENERATE D1.
            MOVE -3.25 TO AMT.
            MOVE "CDEF" TO NAM.
            GENERATE D1.
            TERMINATE R.
            CLOSE PRT.
            DISPLAY "DONE".
            STOP RUN.
        """), "§2023:13.18.53.4 GR1, GR3, §2023:13.18.54.4 GR3, GR4, GR7c.1, §2023:13.18.40.5", "DONE\n")
    {
        Files = new Dictionary<string, string> { ["rptsource.txt"] = "AB    12.50\nCDEF   3.25-\n        9.25\n" },
    };

    /// <summary>f3method: an exception-checking PERFORM in a method (kb/Work PB7251 IL closures). Its WHEN handler is a lambda the run unit's frame stack holds, and it runs
    /// the handler through the method's local functions, which therefore live in a class frame the lambda's delegate holds, as do LOCAL-STORAGE N and the object's
    /// <c>this</c> (W, an instance item). RAISE EXCEPTION EC-USER-DEMO raises a user-defined condition, nonfatal (§2023:14.6.13.1.1), whose checking the WHEN phrase
    /// enables; it is associated with the WHEN phrase, so imperative-statement-2 runs (§2023:14.9.28.4 GR17): N 9 + 1 = 10, W 5 + 1 = 6, <c>WHEN N=10 W=6</c>. WHEN COMMON
    /// follows (GR17, GR19): <c>COMMON</c>. The condition is nonfatal, so execution continues after the RAISE (GR20), reading the variables the handler changed:
    /// <c>AFTER N=10 W=6</c>. The end of the PERFORM begins at FINALLY (GR16): <c>FINALLY</c>; the method returns and the driver displays <c>DONE</c>.</summary>
    public static readonly CilWitnessProgram PerformFormat3InAMethod = new("f3method", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. F3MDRV.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS F3MCLS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 O USAGE OBJECT REFERENCE F3MCLS.
        PROCEDURE DIVISION.
        MAIN.
            INVOKE F3MCLS "NEW" RETURNING O.
            INVOKE O "DOIT".
            DISPLAY "DONE".
            STOP RUN.
        END PROGRAM F3MDRV.
        IDENTIFICATION DIVISION.
        CLASS-ID. F3MCLS INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 W PIC 9 VALUE 5.
        PROCEDURE DIVISION.
        METHOD-ID. DOIT.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 N PIC 99 VALUE 9.
        PROCEDURE DIVISION.
        MAIN.
            PERFORM
                RAISE EXCEPTION EC-USER-DEMO
                DISPLAY "AFTER N=" N " W=" W
            WHEN EC-USER-DEMO
                ADD 1 TO N
                ADD 1 TO W
                DISPLAY "WHEN N=" N " W=" W
            WHEN COMMON
                DISPLAY "COMMON"
            FINALLY
                DISPLAY "FINALLY"
            END-PERFORM.
        END METHOD DOIT.
        END OBJECT.
        END CLASS F3MCLS.
        """), "§2023:14.6.13.1.1, §2023:14.9.28.4 GR16, GR17, GR19, GR20",
        "WHEN N=10 W=6\nCOMMON\nAFTER N=10 W=6\nFINALLY\nDONE\n");

    /// <summary>methoduse: a method with a USE declarative (kb/Work PB7251 IL closures). The method installs its nonfatal selector, a lambda that calls the method's USE
    /// dispatch, a local function, so the functions live in a class frame the delegate holds. STRING moves "ABC" into T, PIC X(3); before the fourth character the pointer
    /// exceeds T's three positions, so no further data is transferred and EC-OVERFLOW-STRING exists (§2023:14.9.43.4 GR8a, GR8b). There is no ON OVERFLOW phrase, checking
    /// is enabled by the TURN directive, and the method's USE statement names the condition, so its declarative runs (§2023:14.6.13.1.4 GR3): <c>OVERFLOW</c>. It completes
    /// normally and execution continues: <c>T=ABC</c>, then the driver's <c>DONE</c>.</summary>
    public static readonly CilWitnessProgram MethodUseDeclarative = new("methoduse", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MUSEDRV.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS MUSECLS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 O USAGE OBJECT REFERENCE MUSECLS.
        PROCEDURE DIVISION.
        MAIN.
            INVOKE MUSECLS "NEW" RETURNING O.
            INVOKE O "DOIT".
            DISPLAY "DONE".
            STOP RUN.
        END PROGRAM MUSEDRV.
        >>TURN EC-OVERFLOW-STRING CHECKING ON
        IDENTIFICATION DIVISION.
        CLASS-ID. MUSECLS INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. DOIT.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 T PIC X(3).
        PROCEDURE DIVISION.
        DECLARATIVES.
        OV SECTION.
            USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
        OV-P.
            DISPLAY "OVERFLOW".
        END DECLARATIVES.
        MM SECTION.
        MM1.
            STRING "ABCDEF" DELIMITED BY SIZE INTO T.
            DISPLAY "T=" T.
        END METHOD DOIT.
        END OBJECT.
        END CLASS MUSECLS.
        """), "§2023:14.9.43.4 GR8a, GR8b, §2023:14.6.13.1.4 GR3",
        "OVERFLOW\nT=ABC\nDONE\n");

    /// <summary>refmodarg: a reference-modified argument of an INVOKE inside a method (kb/Work PB7251 IL closures). The argument's accessors are lambdas of a closure
    /// environment the method's dispatch, a local function, opens, and they read the ANY LENGTH formal LA through the environment the method body opened around the
    /// function, which the function reaches through its frame. An argument with no phrase passed to a BY REFERENCE formal is passed BY REFERENCE
    /// (§2023:14.9.23.4 GR6a1), and the formal then occupies the argument's storage (§2023:14.2.3 GR8): LA is G, and LG is LA(1:4), then LA(5:4),
    /// whose length M is known only when the program runs, so LG has the ANY LENGTH clause (docs/conformance D-RM1). TG displays
    /// <c>TG:ABCD</c> and moves "wxyz" over it: <c>LA=wxyzEFGHIJ</c>; then <c>TG:EFGH</c> and <c>LA=wxyzwxyzIJ</c>; the driver displays G, which is LA:
    /// <c>G=wxyzwxyzIJ</c>.</summary>
    public static readonly CilWitnessProgram ReferenceModifiedArgumentInAMethod = new("refmodarg", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. REFARG.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS REFARGC.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 O USAGE OBJECT REFERENCE REFARGC.
        01 G PIC X(10) VALUE "ABCDEFGHIJ".
        PROCEDURE DIVISION.
        MAIN.
            INVOKE REFARGC "NEW" RETURNING O.
            INVOKE O "TA" USING G.
            DISPLAY "G=" G.
            STOP RUN.
        END PROGRAM REFARG.
        IDENTIFICATION DIVISION.
        CLASS-ID. REFARGC INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. TG.
        DATA DIVISION.
        LINKAGE SECTION.
        01 LG PIC X ANY LENGTH.
        PROCEDURE DIVISION USING LG.
            DISPLAY "TG:" LG.
            MOVE "wxyz" TO LG.
        END METHOD TG.
        METHOD-ID. TA.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 M PIC 9.
        LINKAGE SECTION.
        01 LA PIC X ANY LENGTH.
        PROCEDURE DIVISION USING LA.
            MOVE 4 TO M.
            INVOKE SELF "TG" USING LA(1:M).
            DISPLAY "LA=" LA.
            INVOKE SELF "TG" USING LA(5:M).
            DISPLAY "LA=" LA.
        END METHOD TA.
        END OBJECT.
        END CLASS REFARGC.
        """), "§2023:14.9.23.4 GR6a1, §2023:14.2.3 GR8",
        "TG:ABCD\nLA=wxyzEFGHIJ\nTG:EFGH\nLA=wxyzwxyzIJ\nG=wxyzwxyzIJ\n");

    /// <summary>oocopygroup: two classes that inherit the same two in either order, one of which has a group in its object data and in a method's LOCAL-STORAGE SECTION, so the
    /// structs of the class carried as a second superclass are declared in its copy too (kb/Work PB7815). Each activation of VIAG has its VALUEs (§2023:14.6.2.3.3) and stores
    /// 3 into the second occurrence; each object has its own copy of the inherited data (§2023:9.3.9): O1 counts 11, 12, and O2 11.</summary>
    public static readonly CilWitnessProgram GroupsOfASecondSuperclass = new("oocopygroup", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        CLASS-ID. Q7E INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. N.
        DATA DIVISION.
        LINKAGE SECTION.
        01  P PIC X(4).
        PROCEDURE DIVISION USING P.
            DISPLAY "E-N".
        END METHOD N.
        END OBJECT.
        END CLASS Q7E.
        IDENTIFICATION DIVISION.
        CLASS-ID. Q7G INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  OG.
            05  OT PIC X(2) VALUE "O=".
            05  ON-1 PIC 99 VALUE 10.
        PROCEDURE DIVISION.
        METHOD-ID. VIAG.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01  GR.
            05  GR1 PIC X(4) VALUE "GRUP".
            05  GRT OCCURS 2.
                10  GRN PIC 9 VALUE 7.
        PROCEDURE DIVISION.
            MOVE 3 TO GRN (2).
            DISPLAY GR.
        END METHOD VIAG.
        METHOD-ID. COUNTUP.
        PROCEDURE DIVISION.
            ADD 1 TO ON-1.
            DISPLAY OG.
        END METHOD COUNTUP.
        END OBJECT.
        END CLASS Q7G.
        IDENTIFICATION DIVISION.
        CLASS-ID. Q7EG INHERITS Q7E Q7G.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS Q7E
            CLASS Q7G.
        END CLASS Q7EG.
        IDENTIFICATION DIVISION.
        CLASS-ID. Q7GE INHERITS Q7G Q7E.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS Q7G
            CLASS Q7E.
        END CLASS Q7GE.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PBQ7.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS Q7EG
            CLASS Q7GE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  O1 USAGE OBJECT REFERENCE Q7EG.
        01  O2 USAGE OBJECT REFERENCE Q7GE.
        PROCEDURE DIVISION.
            INVOKE Q7EG "NEW" RETURNING O1
            INVOKE Q7GE "NEW" RETURNING O2
            INVOKE O1 "VIAG"
            INVOKE O2 "VIAG"
            INVOKE O1 "COUNTUP"
            INVOKE O1 "COUNTUP"
            INVOKE O2 "COUNTUP"
            STOP RUN.
        END PROGRAM PBQ7.
        """), "§2023:9.3.9, §2023:14.9.11.4 GR10",
        "GRUP73\nGRUP73\nO=11\nO=12\nO=11\n");

    /// <summary>dyngroup: a strongly typed group holding a dynamic-capacity table of groups with an object reference leaf, passed BY REFERENCE and returned (kb/Work PB7251
    /// IL closures). The argument's setter, a lambda of a closure environment, recreates the table through a lambda that captures nothing, which is made once, as C# makes it;
    /// the returned group is rebuilt through the table's Recreated, called on the table's reference. G's table starts at its minimum capacity, 1 (§2023:14.6.2.3.2 GRL2.6),
    /// and its second occurrence as a receiving item makes it 2 (§2023:8.5.1.9.3). G and LG are of one type (§2023:14.8.2.2 SR2) and LG occupies G's storage (§2023:14.2.3
    /// GR8): <c>IN:ABC C=2 X2=bb</c>, TT-O (2) refers to O: <c>O2:SET</c>. TAKEG's stores are G's, its third occurrence a third capacity: <c>REF:XYZ C=3 X3=cc</c>. MAKEG's
    /// returning item starts at capacity 1 and is placed into H (§2023:14.9.23.4 GR8): <c>RET:RET C=1 X1=rr</c>, and its TT-O (1) is SELF, the object O references:
    /// <c>SAMEOBJ</c>.</summary>
    public static readonly CilWitnessProgram DynamicTableGroupArgument = new("dyngroup", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        CLASS-ID. DYNGK INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 T TYPEDEF STRONG.
           05 TX PIC X(3).
           05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 4.
              10 TT-O USAGE OBJECT REFERENCE.
              10 TT-X PIC X(2).
        PROCEDURE DIVISION.
        METHOD-ID. TAKEG.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 K PIC 9.
        LINKAGE SECTION.
        01 LG TYPE T.
        PROCEDURE DIVISION USING LG.
            MOVE TC OF LG TO K.
            DISPLAY "IN:" TX OF LG " C=" K " X2=" TT-X OF LG (2).
            IF TT-O OF LG (2) = NULL
                DISPLAY "O2:NULL"
            ELSE
                DISPLAY "O2:SET"
            END-IF.
            MOVE "XYZ" TO TX OF LG.
            MOVE "cc" TO TT-X OF LG (3).
        END METHOD TAKEG.
        METHOD-ID. MAKEG.
        DATA DIVISION.
        LINKAGE SECTION.
        01 RG TYPE T.
        PROCEDURE DIVISION RETURNING RG.
            MOVE "RET" TO TX OF RG.
            MOVE "rr" TO TT-X OF RG (1).
            SET TT-O OF RG (1) TO SELF.
        END METHOD MAKEG.
        END OBJECT.
        END CLASS DYNGK.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DYNGM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS DYNGK.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 T TYPEDEF STRONG.
           05 TX PIC X(3).
           05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 4.
              10 TT-O USAGE OBJECT REFERENCE.
              10 TT-X PIC X(2).
        01 G TYPE T.
        01 H TYPE T.
        01 O USAGE OBJECT REFERENCE DYNGK.
        01 K PIC 9.
        PROCEDURE DIVISION.
        MAIN.
            INVOKE DYNGK "NEW" RETURNING O.
            MOVE "ABC" TO TX OF G.
            MOVE "aa" TO TT-X OF G (1).
            MOVE "bb" TO TT-X OF G (2).
            SET TT-O OF G (2) TO O.
            INVOKE O "TAKEG" USING G.
            MOVE TC OF G TO K.
            DISPLAY "REF:" TX OF G " C=" K " X3=" TT-X OF G (3).
            INVOKE O "MAKEG" RETURNING H.
            MOVE TC OF H TO K.
            DISPLAY "RET:" TX OF H " C=" K " X1=" TT-X OF H (1).
            IF TT-O OF H (1) = O
                DISPLAY "SAMEOBJ"
            ELSE
                DISPLAY "OTHER"
            END-IF.
            STOP RUN.
        END PROGRAM DYNGM.
        """), "§2023:14.6.2.3.2 GRL2.6, §2023:8.5.1.9.3, §2023:14.8.2.2 SR2, §2023:14.2.3 GR8, §2023:14.9.23.4 GR8",
        "IN:ABC C=2 X2=bb\nO2:SET\nREF:XYZ C=3 X3=cc\nRET:RET C=1 X1=rr\nSAMEOBJ\n");

    // ── Interface slots, base calls and by-ref receivers (the IL4 group) ───────

    /// <summary>A default-implemented slot of the program ABI (<c>ICobolProgram.DescribeExternals</c>), which a unit with external items implements and the activation
    /// boundary calls before the CALL transfers control. MAIN's external file XDM-F has LINAGE IS XDM-LN, an external data item; the CALLed XDMSUB's has LINAGE IS 10, no data
    /// item at all, so the linage items are not "external data items" that "refer to the same corresponding storage in each runtime element" (§2023:14.8.4.2). Checking is
    /// enabled in both elements, so EC-EXTERNAL-DATA-MISMATCH is set to exist and "the program call is not successful" (§2023:14.9.4.4 GR3): XDMSUB never runs, and the ON
    /// EXCEPTION phrase displays the exception-name, 31 characters left-justified and space-filled (§2023:15.33.3 RV1): <c>SUB=[EC-EXTERNAL-DATA-MISMATCH      ]</c>, then
    /// <c>DONE</c>.</summary>
    public static readonly CilWitnessProgram ExternalDataMismatch = new("extmismatch", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. XDMMAIN.
        >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT XDM-F ASSIGN "xdm-data".
        DATA DIVISION.
        FILE SECTION.
        FD XDM-F IS EXTERNAL
            LINAGE IS XDM-LN LINES.
        01 XDM-REC PIC X(10).
        WORKING-STORAGE SECTION.
        01 XDM-LN IS EXTERNAL PIC 9(2).
        PROCEDURE DIVISION.
        MAIN-PARA.
            CALL "XDMSUB"
                ON EXCEPTION
                    DISPLAY "SUB=[" FUNCTION EXCEPTION-STATUS "]"
                NOT ON EXCEPTION
                    DISPLAY "NO-CONDITION"
            END-CALL
            DISPLAY "DONE"
            STOP RUN.
        END PROGRAM XDMMAIN.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. XDMSUB.
        >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT XDM-F ASSIGN "xdm-data".
        DATA DIVISION.
        FILE SECTION.
        FD XDM-F IS EXTERNAL
            LINAGE IS 10 LINES.
        01 XDM-REC PIC X(10).
        PROCEDURE DIVISION.
        SUB-PARA.
            DISPLAY "SUB-RAN"
            GOBACK.
        END PROGRAM XDMSUB.
        """), "§2023:14.8.4.2, §2023:14.9.4.4 GR3, §2023:15.33.3 RV1", "SUB=[EC-EXTERNAL-DATA-MISMATCH      ]\nDONE\n");

    /// <summary>A universal INVOKE that a class's dispatch hands to the class it inherits from (a base call). U references a WD object. WD declares TELL, not SHOW, so its
    /// dispatch hands SHOW to WB's, which runs it: "it is the class of the actual object referenced at runtime that is used in resolving a method invocation" (§2023:9.3.6):
    /// <c>WB-SHOW</c>. Neither WD nor WB declares FactoryObject, so the search reaches the standard class BASE, whose FactoryObject "returns a reference to the factory object
    /// associated with that class" (§2023:16.2.2.2 GR1), WD's; that factory's New "returns a reference to the created object" (§2023:16.2.1.2 GR1), a WD object, whose TELL
    /// runs: <c>WD-TELL</c>. STOP RUN, a normal termination.</summary>
    public static readonly CilWitnessProgram OoUniversalBase = new("oouniversalbase", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OOUNIV.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS WD.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 U USAGE OBJECT REFERENCE.
        01 F USAGE OBJECT REFERENCE.
        01 V USAGE OBJECT REFERENCE.
        PROCEDURE DIVISION.
        MAIN-P.
            INVOKE WD "NEW" RETURNING U.
            INVOKE U "SHOW".
            INVOKE U "FactoryObject" RETURNING F.
            INVOKE F "NEW" RETURNING V.
            INVOKE V "TELL".
            STOP RUN.
        END PROGRAM OOUNIV.
        IDENTIFICATION DIVISION.
        CLASS-ID. WB INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. SHOW.
        PROCEDURE DIVISION.
            DISPLAY "WB-SHOW".
        END METHOD SHOW.
        END OBJECT.
        END CLASS WB.
        IDENTIFICATION DIVISION.
        CLASS-ID. WD INHERITS FROM WB.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS WB.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. TELL.
        PROCEDURE DIVISION.
            DISPLAY "WD-TELL".
        END METHOD TELL.
        END OBJECT.
        END CLASS WD.
        """), "§2023:9.3.6, §2023:16.2.2.2 GR1, §2023:16.2.1.2 GR1", "WB-SHOW\nWD-TELL\n");

    /// <summary>A FINAL method and a property's methods, each a non-virtual member implementing its class's object interface (COBOL 2002). FB inherits FA's methods
    /// (§2002:9.3.9: "The subclass has all the methods defined for the inherited class definition"), so INVOKE O "M1" runs FA's FINAL M1: <c>FA-M1</c>. N's PROPERTY clause
    /// defines a get method and a set method (§2002:13.16.40.3 GR1, GR2): N OF O reads 4 (<c>N=4</c>), MOVE 7 TO N OF O sets it, and the next read gives <c>N=7</c>.</summary>
    public static readonly CilWitnessProgram OoFinalAndProperty = new("oofinalproperty", 2002, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OOFINAL.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS FB
            PROPERTY N.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 O USAGE OBJECT REFERENCE FB.
        PROCEDURE DIVISION.
        MAIN-P.
            INVOKE FB "NEW" RETURNING O.
            INVOKE O "M1".
            DISPLAY "N=" N OF O.
            MOVE 7 TO N OF O.
            DISPLAY "N=" N OF O.
            STOP RUN.
        END PROGRAM OOFINAL.
        IDENTIFICATION DIVISION.
        CLASS-ID. FA INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9 VALUE 4 PROPERTY.
        PROCEDURE DIVISION.
        METHOD-ID. M1 FINAL.
        PROCEDURE DIVISION.
            DISPLAY "FA-M1".
        END METHOD M1.
        END OBJECT.
        END CLASS FA.
        IDENTIFICATION DIVISION.
        CLASS-ID. FB INHERITS FROM FA.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS FA.
        END CLASS FB.
        """), "§2002:9.3.9, §2002:13.16.40.3 GR1, GR2", "FA-M1\nN=4\nN=7\n");

    /// <summary>A strongly typed group holding a dynamic-length item, a pointer and a dynamic-capacity table, moved to another item of its type: the move recreates the
    /// receiving table "with a copy of the sending table" (§2023:14.6.9.2, by §2023:14.9.25.4 GR9a), so C's table has G's two occurrences, its dynamic-length TA "the current
    /// content" hello (§2023:14.9.25.4 GR8), TN 05, and TT-P (2) the address of W; the later MOVE to G's first occurrence does not reach the copy:
    /// <c>hello 05 2 abcd WWWW</c>.</summary>
    public static readonly CilWitnessProgram DynamicTableGroupMove = new("dyntablemove", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DTCOPY.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TG IS TYPEDEF STRONG.
           05 TA PIC X DYNAMIC LENGTH LIMIT IS 10.
           05 TP USAGE POINTER.
           05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 5.
              10 TT-X PIC X(2).
              10 TT-P USAGE POINTER.
           05 TN PIC 9(2).
        01 G TYPE TG.
        01 C TYPE TG.
        01 W PIC X(4) VALUE "WWWW".
        01 B PIC X(4) BASED.
        01 K PIC 9.
        PROCEDURE DIVISION.
            MOVE "hello" TO TA OF G
            MOVE 5 TO TN OF G
            MOVE "ab" TO TT-X OF G (1)
            MOVE "cd" TO TT-X OF G (2)
            SET TT-P OF G (2) TO ADDRESS OF W
            MOVE G TO C
            MOVE "zz" TO TT-X OF G (1)
            MOVE TC OF C TO K
            SET ADDRESS OF B TO TT-P OF C (2)
            DISPLAY TA OF C " " TN OF C " " K " "
                TT-X OF C (1) TT-X OF C (2) " " B
            STOP RUN.
        """), "§2023:14.9.25.4 GR8, GR9a, §2023:14.6.9.2", "hello 05 2 abcd WWWW\n");

    /// <summary>ooimport: a class another compilation group publishes, imported by the external repository (§2023:12.3.8.4 GR6, "the information specified for
    /// object-class-name-1 together with the external repository"), named under another word (ACCT for "WITNESS-LEDGER"), and inherited by a class of this group. ACCT "NEW"
    /// makes a LEDGER whose BAL is 0; DEPOSIT 20, then BALANCE: <c>A 0020</c>. SAVINGS's DEPOSIT overrides LEDGER's: it adds RATE (5) to its formal, which the argument N is
    /// (BY REFERENCE, §2023:14.9.23.4 GR6a), so N is 25, and SUPER "DEPOSIT" runs LEDGER's method on the same object (§2023:8.4.3.8.4 GR1: SUPER references the object that
    /// invoked the method), so BAL is 25: <c>N 0025</c>. Through the universal reference U the method is located at run time (§2023:14.9.23.4 GR7b, "the runtime system attempts
    /// to locate the method being invoked"): BALANCE is not SAVINGS's own, so the search goes on into LEDGER's methods in the other assembly (§2023:9.3.6), <c>U 0025</c>; RATE-OF
    /// is SAVINGS's, <c>R 0005</c>. Through the ACCT reference A the object is still a SAVINGS object, so its own DEPOSIT runs: N 5 + 5 = 10, BAL 35: <c>S 0035</c>. STOP RUN, a
    /// normal termination.</summary>
    public static readonly CilWitnessProgram OoImport = new("ooimport", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OOIMPORT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS ACCT AS "WITNESS-LEDGER"
            CLASS SAVINGS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A USAGE OBJECT REFERENCE ACCT.
        01 S USAGE OBJECT REFERENCE SAVINGS.
        01 U USAGE OBJECT REFERENCE.
        01 N PIC 9(4).
        PROCEDURE DIVISION.
        MAIN-PARA.
            INVOKE ACCT "NEW" RETURNING A.
            MOVE 20 TO N.
            INVOKE A "DEPOSIT" USING N.
            INVOKE A "BALANCE" RETURNING N.
            DISPLAY "A " N.
            INVOKE SAVINGS "NEW" RETURNING S.
            MOVE 20 TO N.
            INVOKE S "DEPOSIT" USING N.
            DISPLAY "N " N.
            SET U TO S.
            INVOKE U "BALANCE" RETURNING N.
            DISPLAY "U " N.
            INVOKE U "RATE-OF" RETURNING N.
            DISPLAY "R " N.
            SET A TO S.
            INVOKE A "DEPOSIT" USING N.
            INVOKE A "BALANCE" RETURNING N.
            DISPLAY "S " N.
            STOP RUN.
        END PROGRAM OOIMPORT.

        IDENTIFICATION DIVISION.
        CLASS-ID. SAVINGS INHERITS FROM LEDGER.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS LEDGER AS "WITNESS-LEDGER".
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 RATE PIC 9(4) VALUE 5.
        PROCEDURE DIVISION.
        METHOD-ID. DEPOSIT OVERRIDE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 AMT PIC 9(4).
        PROCEDURE DIVISION USING AMT.
            ADD RATE TO AMT.
            INVOKE SUPER "DEPOSIT" USING AMT.
        END METHOD DEPOSIT.
        METHOD-ID. RATE-OF.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9(4).
        PROCEDURE DIVISION RETURNING R.
            MOVE RATE TO R.
        END METHOD RATE-OF.
        END OBJECT.
        END CLASS SAVINGS.
        """), "§2023:12.3.8.4 GR6, §2023:14.9.23.4 GR6a, GR7b, §2023:8.4.3.8.4 GR1, §2023:9.3.6", "A 0020\nN 0025\nU 0025\nR 0005\nS 0035\n")
    {
        Repository = Fixed("""
            IDENTIFICATION DIVISION.
            CLASS-ID. LEDGER AS "WITNESS-LEDGER" INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            IDENTIFICATION DIVISION.
            OBJECT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 BAL PIC 9(4) VALUE 0.
            PROCEDURE DIVISION.
            METHOD-ID. DEPOSIT.
            DATA DIVISION.
            LINKAGE SECTION.
            01 AMT PIC 9(4).
            PROCEDURE DIVISION USING AMT.
                ADD AMT TO BAL.
            END METHOD DEPOSIT.
            METHOD-ID. BALANCE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 OUT-BAL PIC 9(4).
            PROCEDURE DIVISION RETURNING OUT-BAL.
                MOVE BAL TO OUT-BAL.
            END METHOD BALANCE.
            END OBJECT.
            END CLASS LEDGER.
            """),
    };

    /// <summary>oomulti: a class of two superclasses that share an ancestor (§2023:11.3.4 GR4's diamond: "only one copy of the data for that class is added"), whose second
    /// superclass's definitions it carries as a copy declared after it. SETV stores X1 into MA's V; MB's SHOWB and MC's SHOWC each read V through SELF "GETV", and there is one
    /// copy of MA's data, so both see it: <c>B SEES X1</c>, <c>C SEES X1</c>. Through the universal reference U each method is located at run time in the runtime class's
    /// methods (§2023:14.9.23.4 GR7b, "the runtime system attempts to locate the method being invoked"; §2023:9.3.6): ASKD is MD's own, and SHOWC and SHOWB are found past
    /// MD's methods in its superclasses', so the three lines repeat (<c>D ASKS</c> first). STOP RUN, a normal termination.</summary>
    public static readonly CilWitnessProgram OoMulti = new("oomulti", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OOMULTI.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS MD.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 D USAGE OBJECT REFERENCE MD.
        01 U USAGE OBJECT REFERENCE.
        PROCEDURE DIVISION.
        MAIN-PARA.
            INVOKE MD "NEW" RETURNING D.
            INVOKE D "SETV" USING "X1".
            INVOKE D "SHOWB".
            INVOKE D "SHOWC".
            SET U TO D.
            INVOKE U "ASKD".
            INVOKE U "SHOWC".
            INVOKE U "SHOWB".
            STOP RUN.
        END PROGRAM OOMULTI.

        IDENTIFICATION DIVISION.
        CLASS-ID. MA INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 V PIC X(2).
        PROCEDURE DIVISION.
        METHOD-ID. SETV.
        DATA DIVISION.
        LINKAGE SECTION.
        01 P PIC X(2).
        PROCEDURE DIVISION USING P.
            MOVE P TO V.
        END METHOD SETV.
        METHOD-ID. GETV.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC X(2).
        PROCEDURE DIVISION RETURNING R.
            MOVE V TO R.
        END METHOD GETV.
        END OBJECT.
        END CLASS MA.

        IDENTIFICATION DIVISION.
        CLASS-ID. MB INHERITS FROM MA.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS MA.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. SHOWB.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 T PIC X(2).
        PROCEDURE DIVISION.
            INVOKE SELF "GETV" RETURNING T.
            DISPLAY "B SEES " T.
        END METHOD SHOWB.
        END OBJECT.
        END CLASS MB.

        IDENTIFICATION DIVISION.
        CLASS-ID. MC INHERITS FROM MA.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS MA.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. SHOWC.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 T PIC X(2).
        PROCEDURE DIVISION.
            INVOKE SELF "GETV" RETURNING T.
            DISPLAY "C SEES " T.
        END METHOD SHOWC.
        END OBJECT.
        END CLASS MC.

        IDENTIFICATION DIVISION.
        CLASS-ID. MD INHERITS FROM MB MC.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS MB
            CLASS MC.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. ASKD.
        PROCEDURE DIVISION.
            DISPLAY "D ASKS".
        END METHOD ASKD.
        END OBJECT.
        END CLASS MD.
        """), "§2023:11.3.4 GR4, §2023:14.9.23.4 GR7b, §2023:9.3.6", "B SEES X1\nC SEES X1\nD ASKS\nC SEES X1\nB SEES X1\n");

    /// <summary>oolater: a subclass written before its superclass (§2023:11.3's classes of one compilation group, in any order), so every member of OLD that overrides one of
    /// OLC (its GET PROPERTY N, and the factory's object creation, whose return is the subclass) names a member of a class the module declares after it. The PROPERTY clause
    /// defines OLC's GET and SET methods for N (§2023:13.18.42.4 GR1, GR2), and OLD overrides the GET (§2023:11.7.3 SR3), which an invocation of an OLD object resolves to
    /// (§2023:9.3.6): <c>D=9</c>; an OLC object's implicit GET returns N's VALUE 1, <c>C=1</c>; its implicit SET stores 5, <c>C=5</c>; and OLD's override ignores the stored
    /// value, <c>D=9</c>. STOP RUN, a normal termination.</summary>
    public static readonly CilWitnessProgram OoLater = new("oolater", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OOLATER.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS OLC
            CLASS OLD
            PROPERTY N.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A USAGE OBJECT REFERENCE OLD.
        01 B USAGE OBJECT REFERENCE OLC.
        PROCEDURE DIVISION.
        MAIN-PARA.
            INVOKE OLD "NEW" RETURNING A.
            INVOKE OLC "NEW" RETURNING B.
            DISPLAY "D=" N OF A.
            DISPLAY "C=" N OF B.
            MOVE 5 TO N OF B.
            DISPLAY "C=" N OF B.
            MOVE 7 TO N OF A.
            DISPLAY "D=" N OF A.
            STOP RUN.
        END PROGRAM OOLATER.
        IDENTIFICATION DIVISION.
        CLASS-ID. OLD INHERITS FROM OLC.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS OLC.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. GET PROPERTY N OVERRIDE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 LK PIC 9.
        PROCEDURE DIVISION RETURNING LK.
        MAIN-PARA.
            MOVE 9 TO LK.
        END METHOD.
        END OBJECT.
        END CLASS OLD.
        IDENTIFICATION DIVISION.
        CLASS-ID. OLC INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9 VALUE 1 PROPERTY.
        PROCEDURE DIVISION.
        END OBJECT.
        END CLASS OLC.
        """), "§2023:13.18.42.4 GR1, §2023:13.18.42.4 GR2, §2023:11.7.3 SR3, §2023:9.3.6", "D=9\nC=1\nC=5\nD=9\n");

    /// <summary>Statements that have no code (kb/Work PB8563): CONTINUE is "a no-operation statement" (§2023:14.9.9.1) and EXIT serves only to give a
    /// procedure-name to a point in the program (§2023:14.9.14.4 GR1), first, last and alone in a paragraph and in each branch of a statement that holds them. The
    /// program displays <c>A</c>, then <c>B</c> from the ELSE branch, and <c>C</c>; neither statement has a sequence point, since no code is its own.</summary>
    public static readonly CilWitnessProgram StatementsWithNoCode = new("statements-with-no-code", 2023, Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NOCODE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 V PIC X VALUE "V".
        PROCEDURE DIVISION.
        P1.
            CONTINUE
            DISPLAY "A"
            IF V = "W" CONTINUE ELSE DISPLAY "B" END-IF
            IF V = "V" CONTINUE END-IF
            PERFORM 2 TIMES CONTINUE END-PERFORM
            EVALUATE V WHEN "V" CONTINUE WHEN OTHER CONTINUE END-EVALUATE
            PERFORM P2 THRU P3
            CONTINUE.
        P1B.
            DISPLAY "C"
            STOP RUN.
        P2.
            CONTINUE.
        P3.
            EXIT.
        """), "CONTINUE is a no-operation statement (§2023:14.9.9.1)", "A\nB\nC\n");

    /// <summary>The accepted witnesses the IL emitter takes today: every family each one's tree holds is Converted.</summary>
    public static IReadOnlyList<CilWitnessProgram> Admitted => [.. All.Where(static w => w.Pending.Count == 0)];


    /// <summary>Every accepted witness.</summary>
    public static IReadOnlyList<CilWitnessProgram> All { get; } =
        [Cil2, Cil3, Cil5, Cil5At85, Cil5At2002, DisplayForms, DisplayNoAdvancing, DisplayUponSyserr, MoveForms, MoveAt85, AddForms,
         AddAt2002, AddAt2014, GobackMidParagraph, ErrorDeviceNoAdvancingAndNoValue, NumericItemForms, NumericEditedAndFloat, GroupMove, BitAndNationalGroups,
         StringForms, UnstringForms, UnstringAllAndContiguous, InspectForms, AcceptForms, SetForms,
         GoToDepending, PerformTimes, PerformVarying, PerformUntil, PerformTestAfter, EvaluateForms, SearchForms, SearchVarying, .. IntrinsicCilWitnesses.All,
         AddSizeError, DivideRemainder, DivideByZeroRemainder, ComputeSizeError, RoundedModes, ComputeExpressions,
         RaiseDeclarative, RaiseResumeNext, PointerForms, PointerBased, FreeNotAllocated, ExternalAndGlobal, GlobalConditionStore, CallForms, CallChecked, CallUsing, PublishedGroup, LinkageFormals, LinkageReturning,
         SequentialFile, IndexedAlternateKey, FileUseProcedure, RenamesStore, ValidateConditions, ValidateStatus, TableSort, NamesTimesAndTableSorts, NamesCallAndTableSort, NamesValidateVarying, SortProcedures, SortUsingGiving, ReportCounters, ReportSourceAndSum,
         OoForms, OoImport, OoMulti, OoLater, GroupsOfASecondSuperclass, PerformFormat3InAMethod, MethodUseDeclarative, ReferenceModifiedArgumentInAMethod, DynamicTableGroupArgument,
         ExternalDataMismatch, OoUniversalBase, OoFinalAndProperty, DynamicTableGroupMove,
         SwitchExpressions, TypePatterns, PropertyPatternFatal, CapturedIncrement, FormatGuardedStep, UnsignedWideSeed, StatementsWithNoCode];
}
