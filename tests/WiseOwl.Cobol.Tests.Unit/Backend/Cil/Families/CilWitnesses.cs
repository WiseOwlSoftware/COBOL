// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// THE WITNESSES OF THE CIL BACK ENDS (kb/Work PB6834 P6, PB6939): the lead's probes, and one program per shape of the Converted families the
/// IL printer prints (<see cref="Admitted"/>), or of a family it waits on (<see cref="Waiting"/>). Each expected output is COMPUTED FROM THE RULE ITS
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
        "HELLO WORLD\n000000000000000014+0006\n+0006\n") { Pending = [EmitFamily.PlaceAccess] };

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
        "N=003 W=-12345678901234567890 x y\nNOADV!\n890\n") { Pending = [EmitFamily.PlaceAccess] };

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
        """), "§2023:14.7.7 GR4, §2023:14.9.2.4 GR1", "03 12\n-092\n14\n09\n") { Pending = [EmitFamily.PlaceAccess] };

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
        """), "§2002:14.8.2.3 GR1", "15 +01\n") { Pending = [EmitFamily.PlaceAccess] };

    /// <summary>ADD under COBOL 2014, by the 2014 text: the same program gives the same values (§2014:14.9.2.3 GR1):
    /// <c>15 +01</c>.</summary>
    public static readonly CilWitnessProgram AddAt2014 = new("add2014", 2014, AddAt2002.Source.Replace("ADD2002", "ADD2014", StringComparison.Ordinal),
        "§2014:14.9.2.3 GR1", "15 +01\n") { Pending = [EmitFamily.PlaceAccess] };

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
        """), "§2023:14.7.5 GR8", "SE 998\nOK 999\n") { Pending = [EmitFamily.PlaceAccess, EmitFamily.Unconverted] };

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
        """), "§2023:14.7.5 GR8", "SE 3 2\n") { Pending = [EmitFamily.PlaceAccess, EmitFamily.Unconverted] };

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
        """), "§2023:14.7.5 GR8", "SE 007\n") { Pending = [EmitFamily.Unconverted] };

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
    /// the IL printer's, which prints the same initial value from the tree), and the equivalence test holds the three back ends equal:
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

    /// <summary>The accepted witnesses the IL printer takes today: every family each one's tree holds is Converted.</summary>
    public static IReadOnlyList<CilWitnessProgram> Admitted => [.. All.Where(static w => w.Pending.Count == 0)];

    /// <summary>The accepted witnesses that wait for a family's conversion (<see cref="CilWitnessProgram.Pending"/>).</summary>
    public static IReadOnlyList<CilWitnessProgram> Waiting => [.. All.Where(static w => w.Pending.Count > 0)];

    /// <summary>Every accepted witness.</summary>
    public static IReadOnlyList<CilWitnessProgram> All { get; } =
        [Cil2, Cil3, Cil5, Cil5At85, Cil5At2002, DisplayForms, DisplayNoAdvancing, DisplayUponSyserr, MoveForms, MoveAt85, AddForms,
         AddAt2002, AddAt2014, AddSizeError, DivideRemainder, DivideByZeroRemainder, ComputeSizeError, RoundedModes, ComputeExpressions, GobackMidParagraph, ErrorDeviceNoAdvancingAndNoValue, NumericItemForms, NumericEditedAndFloat];
}
