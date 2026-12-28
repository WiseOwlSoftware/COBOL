// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ISO §2023:8.3.5 SR2: the characters comma and semicolon, "immediately followed by a space, are separators that may be used anywhere the separator space is used". So a list of
/// arguments, of subscripts or of the parts of a reference modifier has one value whichever of the three stands at each of its spaces. Each form below is written with spaces, with a
/// separator comma and a separator semicolon at each of its spaces in turn, and with them at every space, two of them at some; every line of the program's output for a form is the same.
/// </summary>
public sealed partial class SeparatorInArgumentListTests : WiseOwlCobolTestBase
{
    /// <summary>The first edition that has the form; <c>C</c>, a value computed, or <c>D</c>, one displayed; and the form.</summary>
    private const string Forms = """
        85 C FUNCTION MAX ( N ( M + 6 ) 3 )
        85 C FUNCTION MAX ( N ( M + 5 ) * 2 M )
        85 C FUNCTION MAX ( N * ( M + 5 ) - 1 M )
        85 C FUNCTION MAX ( FUNCTION MIN ( 1 2 ) 3 )
        85 C FUNCTION MAX ( EL ( 1 ) EL OF T ( M ) EL IN T ( M - 1 ) )
        85 C FUNCTION MAX ( EL ( ALL ) )
        85 C FUNCTION MAX ( F2 ( ALL 1 ) F2 ( 1 ALL ) )
        85 C FUNCTION MAX ( F2 OF F1 OF T2 ( 1 1 ) 2 )
        85 C FUNCTION MAX ( FUNCTION LENGTH ( X ) FUNCTION SUM ( 1 2 3 ) )
        85 C FUNCTION MAX ( ( N + 1 ) / 2 ( M ) 1 )
        85 C FUNCTION MAX ( N ** M M )
        85 C FUNCTION MAX ( - N M )
        85 C FUNCTION MIN ( N - M M )
        85 C FUNCTION MAX ( ZERO ( M ) )
        85 C FUNCTION LENGTH ( X ( 2 : 3 ) )
        85 C FUNCTION MOD ( N M )
        85 D FUNCTION MAX ( X "abd" )
        85 D FUNCTION MAX ( X ( 2 : ) X ( 1 : M ) )
        85 D FUNCTION REVERSE ( FUNCTION LOWER-CASE ( X ) )
        85 D EL ( M - 1 )
        85 D F2 ( M M )
        85 D X ( M : M )
        85 D X ( N - 5 : ( M + 1 ) )
        85 D X ( FUNCTION MIN ( M 3 ) : FUNCTION LENGTH ( X ) - ( M + 1 ) )
        2002 C FUNCTION MAX ( EL ( FUNCTION MIN ( 1 2 ) ) 3 )
        2002 C FUNCTION MAX ( F2 ( M ( M + 1 ) ) F2 ( 1 M ) )
        2002 C MAX ( UDF2 ( 1 M ) UDF2 ( 7 ) )
        2002 C FUNCTION MAX ( FUNCTION UDF2 ( 1 OMITTED ) FUNCTION UDF0 )
        2002 C FUNCTION MAX ( FUNCTION UDF0 ( M ) ( N ) )
        2002 C MAX ( PI ( 1 + 5 ) * 2 M )
        2002 C MAX ( RANDOM ( M ) 1 )
        2002 C FUNCTION INTEGER-OF-BOOLEAN ( BB B-AND ( BB B-OR B"0001" ) )
        2002 C FUNCTION INTEGER-OF-BOOLEAN ( B-NOT BB )
        2002 C MAX ( O :: "FOUR" 3 )
        2002 C MAX ( O :: "ADDUP" ( 1 2 ) 3 )
        2002 C MAX ( O :: "ADDUP" ( N ( M + 1 ) ) 3 )
        2002 D FUNCTION BOOLEAN-OF-INTEGER ( M ( 4 ) )
        2002 D EL ( ( M ) )
        2002 D F2 ( M ( M ) )
        2002 D F2 ( M M ) ( 1 : 1 )
        2002 D UDFP ( ADDRESS OF EL ( M ) )
        2014 C FUNCTION LENGTH ( FUNCTION UPPER-CASE ( X ( 2 : 3 ) ) ( 1 : M ) )
        2014 D FUNCTION TRIM ( X LEADING )
        2014 D FUNCTION UPPER-CASE ( FUNCTION TRIM ( X TRAILING ) )
        2023 C FUNCTION FIND-STRING ( X "C" LAST ANYCASE )
        2023 D FUNCTION SUBSTITUTE ( X FIRST "a" "b" LAST "c" "d" )
        2023 D FUNCTION CONCAT ( X ( M : ) FUNCTION CHAR ( 67 ) )
        2023 D FUNCTION CONVERT ( X ANUM ANUM HEX )
        """;

    /// <summary>What the forms call: a class and three functions, from COBOL-2002.</summary>
    private const string Definitions = """
        IDENTIFICATION DIVISION.
        CLASS-ID. SILK INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. ADDUP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC 99.
        01 B PIC 99.
        01 R PIC 99.
        PROCEDURE DIVISION USING A B RETURNING R.
        ADD A B GIVING R.
        END METHOD ADDUP.
        METHOD-ID. FOUR.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 99.
        PROCEDURE DIVISION RETURNING R.
        MOVE 4 TO R.
        END METHOD FOUR.
        END OBJECT.
        END CLASS SILK.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UDF0.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 99.
        PROCEDURE DIVISION RETURNING R.
        MOVE 4 TO R.
        END FUNCTION UDF0.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UDF2.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC 99.
        01 B PIC 99.
        01 R PIC 99.
        PROCEDURE DIVISION USING A OPTIONAL B RETURNING R.
        IF B OMITTED MOVE A TO R ELSE ADD A B GIVING R.
        END FUNCTION UDF2.
        IDENTIFICATION DIVISION.
        FUNCTION-ID. UDFP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 P USAGE POINTER.
        01 R PIC 99.
        PROCEDURE DIVISION USING BY VALUE P RETURNING R.
        IF P = NULL MOVE 1 TO R ELSE MOVE 2 TO R.
        END FUNCTION UDFP.

        """;

    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ASeparatorCommaOrSemicolonAtAnySpaceOfAList_IsTheSpace(int edition)
    {
        bool later = edition >= 2002;
        var program = new StringBuilder(later ? Definitions : "").Append("IDENTIFICATION DIVISION.\nPROGRAM-ID. SIAL.\n");
        if (later) program.Append("ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY. FUNCTION ALL INTRINSIC FUNCTION UDF0 FUNCTION UDF2 FUNCTION UDFP CLASS SILK.\n");
        program.Append("""
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 N PIC 99 VALUE 7.
            01 M PIC 99 VALUE 2.
            01 V PIC 99V9999.
            01 X PIC X(5) VALUE "abcde".
            01 TV PIC X(10) VALUE "0102030405".
            01 T REDEFINES TV.
            05 EL PIC 99 OCCURS 5.
            01 TV2 PIC X(18) VALUE "111213212223313233".
            01 T2 REDEFINES TV2.
            05 F1 OCCURS 3.
            10 F2 PIC 99 OCCURS 3.

            """);
        if (later) program.Append("01 BB PIC 1(4) VALUE B\"1010\".\n01 O OBJECT REFERENCE SILK.\n");
        program.Append("PROCEDURE DIVISION.\nP1.\n");
        if (later) program.Append("INVOKE SILK \"NEW\" RETURNING O.\n");
        var written = new List<(int Form, string Text)>();
        string[] forms = Forms.Split('\n');
        for (int i = 0; i < forms.Length; i++)
        {
            string[] parts = forms[i].Trim().Split(' ', 3);
            if (int.Parse(parts[0], System.Globalization.CultureInfo.InvariantCulture) > edition) continue;
            foreach (string text in Spellings(parts[2]))
            {
                program.Append(parts[1] == "C" ? $"COMPUTE V = {text}\nDISPLAY V.\n" : $"DISPLAY {text}\n.\n");
                written.Add((i, text));
            }
        }
        program.Append("STOP RUN.\n");

        var (ok, stdout, detail) = CompileAndRun(program.ToString(), edition);

        Assert.True(ok, detail);
        string[] values = stdout.ReplaceLineEndings("\n").Split('\n');
        Assert.Equal(written.Count, values.Length);
        var different = written.Zip(values).GroupBy(w => w.First.Form)
            .SelectMany(form => form.Where(w => w.Second != form.First().Second).Select(w => $"{w.First.Text} is {w.Second}, not {form.First().Second}"));
        Assert.Empty(different);
    }

    /// <summary><paramref name="form"/> as written, then with separators at its spaces.</summary>
    private static IEnumerable<string> Spellings(string form)
    {
        string[] words = [.. Words().Matches(form).Select(m => m.Value)];
        int spaces = words.Length - 1;
        yield return form;
        for (int at = 0; at < spaces; at++)
            foreach (string separator in new[] { ", ", "; " })
                yield return Join(i => i == at ? separator : " ");
        yield return Join(_ => ", ");
        yield return Join(i => i % 2 == 0 ? " , , " : " ; ");

        string Join(Func<int, string> separator) => string.Concat(words.Select((word, i) => i < spaces ? word + separator(i) : word));
    }

    [GeneratedRegex("[A-Z]*\"[^\"]*\"|[^ ]+")]
    private static partial Regex Words();
}
