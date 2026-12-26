// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// THE LENGTH OF A RESULT WHOSE TWO SIDES DESCRIBE ITS TABLE DIFFERENTLY, EACH SIDE COMPILED ALONE (kb/Work PB9174). The result "is the content of the data item referenced by
/// that RETURNING phrase" (ISO §2023:14.6.5, §2014:14.6.5, §2002:14.5.5), the activated element's: of an occurs-depending item the occurrences its data-name-1 gives
/// (§2023:13.18.38.4 GR8), and of any other item the whole. The activating element sees a prototype or an interface whose table depends on the formal parameter. The
/// suite tests <c>pb9174_*</c> hold the pairs every reading gives one length; here each expected length is the activated element's own.
/// </summary>
public sealed class ResultLengthAcrossCompilationsTests
{
    /// <summary>One activated element: its RETURNING item, its statements and its local storage. Each is called with 3 and with 2.</summary>
    private sealed record Element(string Name, string Returning, string Statements, string Locals, string Seen, string With3, string With2);

    private const string SeenByA = "02 N PIC 9. 02 E PIC X OCCURS 1 TO 5 DEPENDING ON A.";

    private static readonly Element[] Elements =
    [
        new("MIN", "02 N PIC 9. 02 E PIC X OCCURS 1 TO 5 DEPENDING ON N.", "MOVE \"5abcde\" TO R MOVE A TO N.", "", SeenByA, "3abc", "2ab"),
        new("MLO", "02 N PIC 9. 02 E PIC X OCCURS 1 TO 5 DEPENDING ON K.", "MOVE 5 TO K MOVE \"7abcde\" TO R MOVE A TO K.", "01 K PIC 9.", SeenByA, "7abc", "7ab"),
        // one length: a table of a fixed number of occurrences, and the elementary item an alphanumeric group is equivalent to (§2023:9.3.8.2.3)
        new("MFI", "02 N PIC 9. 02 E PIC X OCCURS 5.", "MOVE \"8abcde\" TO R.", "", SeenByA, "8abcde", "8abcde"),
        new("MON", "02 E PIC X(6).", "MOVE \"9abcde\" TO R.", "", SeenByA, "9abcde", "9abcde"),
        // another division of the same six positions: occurrences of two, and a table that starts later
        new("MTW", "02 E PIC XX OCCURS 1 TO 3 DEPENDING ON K.", "MOVE 3 TO K MOVE \"6abcde\" TO R MOVE A TO K.", "01 K PIC 9.", SeenByA, "6abcde", "6abc"),
        new("MTH", "02 P PIC XXX. 02 E PIC X OCCURS 0 TO 3 DEPENDING ON K.", "MOVE 3 TO K MOVE \"5abcde\" TO R COMPUTE K = A - 2.", "01 K PIC 9.", SeenByA, "5abc", "5ab"),
    ];

    /// <summary>Variable-length groups (§2023:8.5.1.12) and national occurrences; a dynamic-capacity table's capacity is the count of the occurs-depending table it corresponds
    /// to (§2023:8.5.1.12.3).</summary>
    private static readonly Element[] VariableElements =
    [
        new("DYC", "02 N PIC X. 02 E PIC X OCCURS DYNAMIC.", "MOVE \"2\" TO N PERFORM VARYING K FROM 1 BY 1 UNTIL K > A MOVE V(K:1) TO E(K) END-PERFORM.",
            "01 K PIC 9. 01 V PIC X(5) VALUE \"abcde\".", "02 N PIC X. 02 E PIC X OCCURS 1 TO 5 DEPENDING ON A.", "2abc", "2ab"),
        new("DLI", "02 D PIC X DYNAMIC LENGTH LIMIT 9. 02 N PIC 9. 02 E PIC X OCCURS 1 TO 5 DEPENDING ON N.",
            "MOVE \"xyz\" TO D MOVE 5 TO N PERFORM VARYING K FROM 1 BY 1 UNTIL K > 5 MOVE V(K:1) TO E(K) END-PERFORM MOVE A TO N.",
            "01 K PIC 9. 01 V PIC X(5) VALUE \"abcde\".", "02 D PIC X DYNAMIC LENGTH LIMIT 9. " + SeenByA, "xyz3abc", "xyz2ab"),
        new("DLF", "02 D PIC X DYNAMIC LENGTH LIMIT 9. 02 N PIC 9. 02 E PIC X OCCURS 5.",
            "MOVE \"xy\" TO D MOVE 7 TO N PERFORM VARYING K FROM 1 BY 1 UNTIL K > 5 MOVE V(K:1) TO E(K) END-PERFORM.",
            "01 K PIC 9. 01 V PIC X(5) VALUE \"abcde\".", "02 D PIC X DYNAMIC LENGTH LIMIT 9. " + SeenByA, "xy7abcde", "xy7abcde"),
    ];

    private static string Function(Element e, bool prototype) => $"""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. F{e.Name}{(prototype ? " IS PROTOTYPE" : "")}.
        DATA DIVISION.
        {(prototype || e.Locals.Length == 0 ? "" : "LOCAL-STORAGE SECTION. " + e.Locals)}
        LINKAGE SECTION.
        01 A PIC 9.
        01 R. {(prototype ? e.Seen : e.Returning)}
        PROCEDURE DIVISION USING A RETURNING R.
        {(prototype ? "" : "    " + e.Statements)}
        END FUNCTION F{e.Name}.

        """;

    private static string Method(Element e, bool prototype, string over = "") => $"""
        IDENTIFICATION DIVISION.
        METHOD-ID. {e.Name}{over}.
        DATA DIVISION.
        {(prototype || e.Locals.Length == 0 ? "" : "LOCAL-STORAGE SECTION. " + e.Locals)}
        LINKAGE SECTION.
        01 A PIC 9.
        01 R. {(prototype ? e.Seen : e.Returning)}
        PROCEDURE DIVISION USING A RETURNING R.
        {(prototype ? "" : "    " + e.Statements)}
        END METHOD {e.Name}.

        """;

    private static void Compile(string dir, string name, string source, int edition)
    {
        string src = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
        var r = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"), SourceFormat: InitialReferenceFormat.Free));
        Assert.True(r.Success, name + ": " + string.Join("\n", r.Diagnostics.Errors()));
    }

    private static void Runs(string dir, string program, IEnumerable<string> expected)
    {
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, program + ".dll"), dir);
        Assert.True(exit == 0, stdout + stderr);
        Assert.Equal(string.Join("\n", expected), stdout.ReplaceLineEndings("\n").TrimEnd('\n'));
    }

    private static void WithDirectory(string tag, Action<string> body)
    {
        string dir = ScratchDirectory.Create(tag);
        try { body(dir); }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static IEnumerable<string> Lines(IEnumerable<Element> elements) => elements.Select(e => $"{e.Name} [{e.With3}] [{e.With2}]");

    [Theory, InlineData(2002, false), InlineData(2014, false), InlineData(2023, false), InlineData(2014, true), InlineData(2023, true)]
    // Each function is compiled alone; the program sees its prototype. EC-BOUND-ODO is checked: no count is out of bounds, so nothing is raised.
    public void AFunctionSeenThroughItsPrototype_HasTheLengthTheFunctionGivesIt(int edition, bool variableLength)
    {
        var elements = variableLength ? VariableElements : Elements;
        WithDirectory($"result-length-f{edition}{variableLength}", dir =>
        {
            foreach (var e in elements) Compile(dir, "F" + e.Name, Function(e, prototype: false), edition);
            Compile(dir, "P9174F", ">>TURN EC-BOUND-ODO CHECKING ON\n" + string.Concat(elements.Select(e => Function(e, prototype: true))) + $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P9174F.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY. {string.Join(" ", elements.Select(e => $"FUNCTION F{e.Name}"))}.
                PROCEDURE DIVISION.
                {string.Join("\n", elements.Select(e => $"    DISPLAY \"{e.Name} [\" F{e.Name}(3) \"] [\" F{e.Name}(2) \"]\""))}
                    STOP RUN.
                END PROGRAM P9174F.
                """, edition);
            Runs(dir, "P9174F", Lines(elements));
        });
    }

    [Theory, InlineData(2002), InlineData(2014), InlineData(2023)]
    // The interface, the class and the program are three compilations; the class's own method and the interface's give one result.
    public void AMethodSeenThroughAnInterface_HasTheLengthTheMethodGivesIt(int edition)
    {
        WithDirectory($"result-length-i{edition}", dir =>
        {
            Compile(dir, "P9174IF", "IDENTIFICATION DIVISION.\nINTERFACE-ID. P9174I.\nPROCEDURE DIVISION.\n"
                + string.Concat(Elements.Select(e => Method(e, prototype: true))) + "END INTERFACE P9174I.\n", edition);
            Compile(dir, "P9174CL", """
                IDENTIFICATION DIVISION.
                CLASS-ID. P9174K INHERITS BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY. CLASS BASE INTERFACE P9174I.
                IDENTIFICATION DIVISION.
                OBJECT. IMPLEMENTS P9174I.
                PROCEDURE DIVISION.

                """ + string.Concat(Elements.Select(e => Method(e, prototype: false))) + "END OBJECT.\nEND CLASS P9174K.\n", edition);
            Compile(dir, "P9174M", $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P9174M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY. CLASS P9174K INTERFACE P9174I.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 O USAGE OBJECT REFERENCE P9174K.
                01 I USAGE OBJECT REFERENCE P9174I.
                PROCEDURE DIVISION.
                    INVOKE P9174K "NEW" RETURNING O
                    SET I TO O
                {string.Join("\n", Elements.Select(e => $"    DISPLAY \"{e.Name} [\" I :: \"{e.Name}\" (3) \"] [\" I :: \"{e.Name}\" (2) \"]\""))}
                {string.Join("\n", Elements.Select(e => $"    DISPLAY \"{e.Name} [\" O :: \"{e.Name}\" (3) \"] [\" O :: \"{e.Name}\" (2) \"]\""))}
                    STOP RUN.
                END PROGRAM P9174M.
                """, edition);
            Runs(dir, "P9174M", Lines(Elements).Concat(Lines(Elements)));
        });
    }

    [Theory, InlineData(2002), InlineData(2014), InlineData(2023)]
    // The superclass, a subclass that overrides its factory methods and the program are three compilations. The program's reference is described with the superclass, and an
    // activation of the superclass's own method, whose count is 5, stands before each of the overriding method.
    public void AnOverridingMethodOfAnotherCompilation_HasTheLengthItGivesItself(int edition)
    {
        WithDirectory($"result-length-o{edition}", dir =>
        {
            Compile(dir, "P9174SU", """
                IDENTIFICATION DIVISION.
                CLASS-ID. P9174S INHERITS BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY. CLASS BASE.
                IDENTIFICATION DIVISION.
                FACTORY.
                PROCEDURE DIVISION.

                """ + string.Concat(Elements.Select(e => Method(e with { Returning = e.Seen, Statements = "MOVE \"0vwxyz\" TO R.", Locals = "" }, prototype: false)))
                + "END FACTORY.\nEND CLASS P9174S.\n", edition);
            Compile(dir, "P9174SB", """
                IDENTIFICATION DIVISION.
                CLASS-ID. P9174D INHERITS P9174S.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY. CLASS P9174S.
                IDENTIFICATION DIVISION.
                FACTORY.
                PROCEDURE DIVISION.

                """ + string.Concat(Elements.Select(e => Method(e, prototype: false, over: " OVERRIDE"))) + "END FACTORY.\nEND CLASS P9174D.\n", edition);
            Compile(dir, "P9174V", $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P9174V.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY. CLASS P9174S CLASS P9174D.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 F USAGE OBJECT REFERENCE FACTORY OF P9174S.
                PROCEDURE DIVISION.
                    SET F TO P9174D
                {string.Join("\n", Elements.Select(e => $"    DISPLAY \"{e.Name} [\" P9174S :: \"{e.Name}\" (5) \"] [\" F :: \"{e.Name}\" (3) \"] [\" P9174S :: \"{e.Name}\" (5) \"] [\" F :: \"{e.Name}\" (2) \"]\""))}
                    STOP RUN.
                END PROGRAM P9174V.
                """, edition);
            Runs(dir, "P9174V", Elements.Select(e => $"{e.Name} [0vwxyz] [{e.With3}] [0vwxyz] [{e.With2}]"));
        });
    }
}
