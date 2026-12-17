// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// THE WITNESSES OF THE INTRINSIC FUNCTIONS (<c>EmitFamily.IntrinsicFunctions</c>): one program per group of the function catalogue, each compiled by the C# back end and the two
/// CIL back ends and run, the three outputs equal and equal to the output worked below from the rule the witness cites (never copied from a run). Every argument is a data item,
/// so the call is a run-time call the nodes make (a literal argument folds to a constant, which no node witnesses). The numeric results are moved or computed into signed items, whose
/// device form is the implementor-defined conversion of §2023:14.9.11.4 GR1 (docs/conformance/7/DOC-A.1-56.md): the PICTURE's digit positions zero-padded and a leading sign.
/// </summary>
internal static class IntrinsicCilWitnesses
{
    /// <summary>The character functions (§2023:15.97.4 RV1, §2023:15.57.4 RV1, §2023:15.78.4 RV1, §2023:15.96.4 RV3, §2023:15.87.4 RV2): S is <c>abCde</c>, so UPPER-CASE
    /// is <c>ABCDE</c>, LOWER-CASE <c>abcde</c> and REVERSE <c>edCba</c> (character j of the result is character n - j + 1 of the argument); TRIM of <c>  hi  </c> keeps the characters from
    /// the leftmost non-space through the rightmost non-space, <c>hi</c>; SUBSTITUTE replaces the match <c>C</c> with <c>XY</c>, <c>abXYde</c>.</summary>
    public static readonly CilWitnessProgram CharacterFunctions = new("intrchar", 2023, CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INTRCHAR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 S PIC X(5) VALUE "abCde".
        01 T PIC X(6) VALUE "  hi  ".
        01 R PIC X(6).
        PROCEDURE DIVISION.
            MOVE FUNCTION UPPER-CASE(S) TO R
            DISPLAY R
            MOVE FUNCTION LOWER-CASE(S) TO R
            DISPLAY R
            MOVE FUNCTION REVERSE(S) TO R
            DISPLAY R
            DISPLAY "[" FUNCTION TRIM(T) "]"
            DISPLAY FUNCTION SUBSTITUTE(S "C" "XY")
            STOP RUN.
        """), "§2023:15.97.4 RV1, §2023:15.57.4 RV1, §2023:15.78.4 RV1, §2023:15.96.4 RV3, §2023:15.87.4 RV2, §2023:14.9.11.4 GR1",
        "ABCDE \nabcde \nedCba \n[hi]\nabXYde\n") { Pending = [EmitFamily.ExceptionStatements] };

    /// <summary>The integer and arithmetic functions (§2023:15.64.4 RV1 and its NOTE table, §2023:15.77.4 RV1, §2023:15.7.4 RV1, §2023:15.44.4 RV1): A is -11 and B is 5. MOD is
    /// A - B * INTEGER(A / B) = -11 - 5 * (-3) = 4 (the NOTE's row -11, 5, 4); REM is A - B * INTEGER-PART(A / B) = -11 - 5 * (-2) = -1; ABS is 11; INTEGER of A / B = -2.2 is the
    /// greatest integer not above it, -3; FACTORIAL of B is 120; SQRT of B - A = 16 is 4.</summary>
    public static readonly CilWitnessProgram IntegerFunctions = new("intrint", 2023, CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INTRINT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC S9(4) VALUE -11.
        01 B PIC S9(4) VALUE 5.
        01 N PIC S9(4).
        PROCEDURE DIVISION.
            MOVE FUNCTION MOD(A B) TO N
            DISPLAY N
            MOVE FUNCTION REM(A B) TO N
            DISPLAY N
            MOVE FUNCTION ABS(A) TO N
            DISPLAY N
            MOVE FUNCTION INTEGER(A / B) TO N
            DISPLAY N
            MOVE FUNCTION FACTORIAL(B) TO N
            DISPLAY N
            MOVE FUNCTION SQRT(B - A) TO N
            DISPLAY N
            STOP RUN.
        """), "§2023:15.64.4 RV1, §2023:15.77.4 RV1, §2023:15.7.4 RV1, §2023:15.44.4 RV1, §2023:14.9.11.4 GR1",
        "+0004\n-0001\n+0011\n-0003\n+0120\n+0004\n") { Pending = [EmitFamily.PlaceAccess] };

    /// <summary>The selection and statistical functions (§2023:15.59.4 RV1, §2023:15.76.4 RV1, §2023:15.88.4 RV1, §2023:15.60.4 RV1): over A = -11, B = 5 and C = 3, MAX is the
    /// greatest, 5; MIN the least, -11; SUM -11 + 5 + 3 = -3; RANGE is MAX - MIN = 5 - (-11) = 16; MEAN is the sum over the count, -3 / 3 = -1; MEDIAN the middle of the three ordered
    /// values -11, 3, 5, which is 3.</summary>
    public static readonly CilWitnessProgram StatisticalFunctions = new("intrstat", 2023, CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INTRSTAT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC S9(4) VALUE -11.
        01 B PIC S9(4) VALUE 5.
        01 C PIC S9(4) VALUE 3.
        01 N PIC S9(4).
        PROCEDURE DIVISION.
            MOVE FUNCTION MAX(A B C) TO N
            DISPLAY N
            MOVE FUNCTION MIN(A B C) TO N
            DISPLAY N
            MOVE FUNCTION SUM(A B C) TO N
            DISPLAY N
            MOVE FUNCTION RANGE(A B C) TO N
            DISPLAY N
            MOVE FUNCTION MEAN(A B C) TO N
            DISPLAY N
            MOVE FUNCTION MEDIAN(A B C) TO N
            DISPLAY N
            STOP RUN.
        """), "§2023:15.59.4 RV1, §2023:15.76.4 RV1, §2023:15.88.4 RV1, §2023:15.60.4 RV1, §2023:14.9.11.4 GR1",
        "+0005\n-0011\n-0003\n+0016\n-0001\n+0003\n") { Pending = [EmitFamily.PlaceAccess] };

    /// <summary>The ordinal, date and conversion functions (§2023:15.70.4 RV1, §2023:15.46.4 RV1, §2023:15.22.4 RV1, §2023:15.67.4 RV1, §2023:15.50.4 RV3): ORD of
    /// <c>A</c> is its ordinal position in the native collating sequence, 66 (the character code 65, plus one: the first position is 1); CHAR of 66 is that character; D is 20000101, whose
    /// integer date form is the number of days after December 31, 1600 (integer date 1 is January 1, 1601): 145732; one day later, 145733, is the standard date 20000102; NUMVAL of
    /// <c>-12.50</c> is -12.5; LENGTH of the six-position item V is 6.</summary>
    public static readonly CilWitnessProgram DateOrdAndConversionFunctions = new("intrdate", 2023, CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INTRDATE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 D PIC 9(8) VALUE 20000101.
        01 I PIC 9(7).
        01 C PIC X VALUE "A".
        01 K PIC 9(2) VALUE 66.
        01 V PIC X(6) VALUE "-12.50".
        01 N PIC S9(8).
        01 X PIC S9(4)V99.
        PROCEDURE DIVISION.
            MOVE FUNCTION INTEGER-OF-DATE(D) TO I
            DISPLAY I
            ADD 1 TO I
            MOVE FUNCTION DATE-OF-INTEGER(I) TO N
            DISPLAY N
            MOVE FUNCTION ORD(C) TO N
            DISPLAY N
            MOVE FUNCTION CHAR(K) TO C
            DISPLAY C
            MOVE FUNCTION NUMVAL(V) TO X
            DISPLAY X
            MOVE FUNCTION LENGTH(V) TO N
            DISPLAY N
            STOP RUN.
        """), "§2023:15.70.4 RV1, §2023:15.46.4 RV1, §2023:15.22.4 RV1, §2023:15.67.4 RV1, §2023:15.50.4 RV3, §2023:14.9.11.4 GR1",
        "0145732\n+20000102\n+00000066\nA\n-0012.50\n+00000006\n") { Pending = [EmitFamily.ExceptionStatements] };

    /// <summary>The character functions shown directly (§2023:14.9.11.4 GR1 shows the function's returned value, a character string, as it is; §2023:15.97.4 RV1, §2023:15.57.4 RV1,
    /// §2023:15.78.4 RV1, §2023:15.96.4 RV3, §2023:15.87.4 RV2): S is <c>abCde</c>, so UPPER-CASE is <c>ABCDE</c>, LOWER-CASE <c>abcde</c> and REVERSE <c>edCba</c>; TRIM of
    /// <c>  hi  </c> is <c>hi</c>; SUBSTITUTE replaces the match <c>C</c> with <c>XY</c>: <c>abXYde</c>.</summary>
    public static readonly CilWitnessProgram CharacterFunctionsShown = new("intrshow", 2023, CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. INTRSHOW.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 S PIC X(5) VALUE "abCde".
        01 T PIC X(6) VALUE "  hi  ".
        PROCEDURE DIVISION.
            DISPLAY FUNCTION UPPER-CASE(S)
            DISPLAY FUNCTION LOWER-CASE(S)
            DISPLAY FUNCTION REVERSE(S)
            DISPLAY "[" FUNCTION TRIM(T) "]"
            DISPLAY FUNCTION SUBSTITUTE(S "C" "XY")
            STOP RUN.
        """), "§2023:14.9.11.4 GR1, §2023:15.97.4 RV1, §2023:15.57.4 RV1, §2023:15.78.4 RV1, §2023:15.96.4 RV3, §2023:15.87.4 RV2",
        "ABCDE\nabcde\nedCba\n[hi]\nabXYde\n");

    /// <summary>Every intrinsic-function witness.</summary>
    public static IReadOnlyList<CilWitnessProgram> All { get; } = [CharacterFunctions, CharacterFunctionsShown, IntegerFunctions, StatisticalFunctions, DateOrdAndConversionFunctions];
}
