// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Conformance.RecompiledModuleTests;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A METHOD THAT IS STILL THERE AND IS DESCRIBED OTHERWISE. An invocation binds a method that matches it (ISO §2023:9.3.6): a parameter passed by reference
/// "has the same ALIGNED, ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses" (match rule 3 e)), and the object references are described with the same
/// class-name, FACTORY and ONLY phrases (3 d)); "otherwise, the EC-OO-METHOD exception condition is set to exist" (6)). A module compiled against the other description finds no such method, whatever
/// the .NET types of the two are. A returning item need only be one that a MOVE admits (7)), but the client converts the value from the description it was compiled with, so a method that returns another is not
/// available to it, which is the same condition (§2023:14.9.23.4 GR7b, DOC-A.1-102). Two descriptions that conform (§2023:9.3.8.2.3) are one method: the case, spelling and repetition of a character-string, the names, and an alphanumeric group for the item
/// <c>PIC X(n)</c> of its length. Every case compiles class K, a client and class K again; the client is not compiled again (DESIGN-external-repository §15.4).
/// </summary>
public sealed class RedescribedMethodTests
{
    /// <summary>Two descriptions of the item V, and whether an invocation compiled with the first finds the method described with the second, for a parameter passed by reference and for the returning item.
    /// <paramref name="Takes"/> or <paramref name="Gives"/> is null where the item cannot be one.</summary>
    private sealed record Row(string Before, string After, bool? Takes, bool? Gives, string Config = "", string ConfigAfter = "");

    private static Row Same(string before, string after) => new(before, after, true, true);

    private static Row Other(string before, string after) => new(before, after, false, false);

    private static readonly Dictionary<string, Row> Rows = new()
    {
        ["the character-string is written otherwise"] = Same("PIC XX", "pic x(2)"),
        ["a repetition is written out"] = Same("PIC S9(4)V9(2)", "PIC S9999V99"),
        ["the default USAGE is written"] = Same("PIC 9(4)", "PICTURE IS 9(4) USAGE IS DISPLAY"),
        ["the abbreviation of the USAGE is written out"] = Same("PIC 9(4) COMP-3", "PIC 9(4) USAGE COMPUTATIONAL-3"),
        ["the names of a group's items"] = Same(".\n    02 B PIC 9(2).\n    02 C PIC X(3)", ".\n    02 B2 PIC 9(2).\n    02 C2 PIC X(3)"),
        ["the items of an alphanumeric group of the same length"] = Same(".\n    02 B PIC 9(2).\n    02 C PIC X(3)", ".\n    02 B PIC X(5)"),
        // §2023:14.8.3.2: a returning group and an elementary alphanumeric item of its length conform; 9.3.6 3 e): the group has no PICTURE clause and the item has one.
        ["a group for an item of its length"] = new(".\n    02 B PIC X(5)", "PIC X(5)", false, true),
        ["an item for a group of its length"] = new("PIC X(5)", ".\n    02 B PIC X(5)", false, true),

        ["the number of digits"] = Other("PIC 9(4)", "PIC 9(6)"),
        ["the decimal point, the size kept"] = Other("PIC 9(4)", "PIC 9(2)V99"),
        ["digits after the decimal point"] = Other("PIC 9(4)", "PIC 9(4)V99"),
        ["the sign"] = Other("PIC 9(4)", "PIC S9(4)"),
        ["the place of the sign"] = Other("PIC S9(4) SIGN TRAILING", "PIC S9(4) SIGN LEADING"),
        ["a separate sign"] = Other("PIC S9(4) SIGN TRAILING", "PIC S9(4) SIGN TRAILING SEPARATE"),
        ["packed decimal"] = Other("PIC 9(4)", "PIC 9(4) COMP-3"),
        ["native binary"] = Other("PIC 9(4)", "PIC 9(4) COMP-5"),
        ["binary"] = Other("PIC 9(4) COMP-5", "PIC 9(4) BINARY"),
        ["floating point"] = Other("PIC 9(4)", "COMP-2"),
        ["the precision"] = Other("COMP-1", "COMP-2"),
        ["numeric to alphanumeric"] = Other("PIC 9(4)", "PIC X(4)"),
        ["numeric to numeric-edited"] = Other("PIC 9(4)", "PIC ZZZ9"),
        ["BLANK WHEN ZERO"] = Other("PIC ZZZ9", "PIC ZZZ9 BLANK WHEN ZERO"),
        ["an insertion character"] = Other("PIC ZZZ9.99", "PIC ZZZ9,99"),
        ["the length"] = Other("PIC X(4)", "PIC X(5)"),
        ["alphabetic"] = Other("PIC X(4)", "PIC A(4)"),
        ["national"] = Other("PIC X(4)", "PIC N(4)"),
        ["USAGE BIT"] = Other("PIC 1(8)", "PIC 1(8) USAGE BIT"),
        ["ALIGNED"] = Other("PIC 1(8) USAGE BIT", "PIC 1(8) USAGE BIT ALIGNED"),
        ["JUSTIFIED"] = Other("PIC X(4)", "PIC X(4) JUSTIFIED RIGHT"),
        ["the length of a group"] = Other(".\n    02 B PIC X(4)", ".\n    02 B PIC X(5)"),
        ["ANY LENGTH"] = Other("PIC X(4)", "PIC X ANY LENGTH"),
        ["DYNAMIC LENGTH"] = Other("PIC X(4)", "PIC X DYNAMIC LENGTH LIMIT IS 8"),
        // §2023:9.3.8.2.3: variable-length groups conform when they are compatible, which §2023:8.5.1.12 asks of the places of their variable-length items.
        ["what follows the variable-length item of a group"] = Same(".\n    02 B PIC X DYNAMIC LENGTH LIMIT IS 8.\n    02 C PIC X(2)", ".\n    02 B PIC X DYNAMIC LENGTH LIMIT IS 8.\n    02 C PIC 9(2)"),
        ["the place of the variable-length item of a group"] = Other(".\n    02 B PIC X DYNAMIC LENGTH LIMIT IS 8.\n    02 C PIC X(2)", ".\n    02 C PIC X(2).\n    02 B PIC X DYNAMIC LENGTH LIMIT IS 8"),

        ["the class of an object reference"] = new("OBJECT REFERENCE K", "OBJECT REFERENCE BASE", false, false),
        ["the FACTORY phrase"] = new("OBJECT REFERENCE K", "OBJECT REFERENCE FACTORY OF K", false, false),
        ["the ONLY phrase"] = new("OBJECT REFERENCE K", "OBJECT REFERENCE K ONLY", false, false),
        ["no ONLY phrase"] = new("OBJECT REFERENCE K ONLY", "OBJECT REFERENCE K", false, false),
        ["the ONLY phrase of a factory"] = new("OBJECT REFERENCE FACTORY OF K", "OBJECT REFERENCE FACTORY OF K ONLY", false, false),
        ["no ONLY phrase of a factory"] = new("OBJECT REFERENCE FACTORY OF K ONLY", "OBJECT REFERENCE FACTORY OF K", false, false),
        ["a universal reference"] = new("OBJECT REFERENCE", "OBJECT REFERENCE K", false, false),
        ["a pointer"] = Other("INDEX", "POINTER"),

        ["the currency string"] = Other("PIC $$$9", "PIC $$$9") with { Config = "SPECIAL-NAMES. CURRENCY SIGN IS \"E\" WITH PICTURE SYMBOL \"$\".", ConfigAfter = "SPECIAL-NAMES. CURRENCY SIGN IS \"F\" WITH PICTURE SYMBOL \"$\"." },
        ["the currency symbol, the string kept"] = Same("PIC $$$9", "PIC UUU9") with { Config = "SPECIAL-NAMES. CURRENCY SIGN IS \"E\" WITH PICTURE SYMBOL \"$\".", ConfigAfter = "SPECIAL-NAMES. CURRENCY SIGN IS \"E\" WITH PICTURE SYMBOL \"U\"." },
        ["DECIMAL-POINT IS COMMA"] = Other("PIC ZZ9,99", "PIC ZZ9,99") with { ConfigAfter = "SPECIAL-NAMES. DECIMAL-POINT IS COMMA." },
    };

    private const string K = "P8495K";

    private static string ClassK(string item, string config)
    {
        string repository = "CLASS BASE CLASS K";
        return Class("K", "BASE", repository, "", $"""
            METHOD-ID. TAKE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 V {item}.
            PROCEDURE DIVISION USING V.
                DISPLAY "TOOK".
            END METHOD TAKE.
            METHOD-ID. GIVE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 V {item}.
            PROCEDURE DIVISION RETURNING V.
                DISPLAY "GAVE".
            END METHOD GIVE.
            """).Replace($"REPOSITORY.\n    {repository}.", $"{config}\nREPOSITORY.\n    {repository}.", StringComparison.Ordinal);
    }

    public static TheoryData<string, int, BackendId> Redescriptions()
    {
        var runs = new TheoryData<string, int, BackendId>();
        foreach (var (name, row) in Rows)
        {
            runs.Add(name, 2023, BackendId.CSharp);
            // The DYNAMIC LENGTH clause is of COBOL-2014.
            if (!(row.Before + row.After).Contains("DYNAMIC", StringComparison.Ordinal)) runs.Add(name, 2002, BackendId.CilCecil);
            runs.Add(name, 2014, BackendId.CilSrm);
        }
        return runs;
    }

    [Theory]
    [MemberData(nameof(Redescriptions))]
    public void AMethodDescribedOtherwise_IsNotFound_AndOneThatConformsIs(string name, int edition, BackendId backend)
    {
        var row = Rows[name];
        string dir = ScratchDirectory.Create("redescribed");
        try
        {
            string client = Client("CLASS K", $"01 O OBJECT REFERENCE K.\n01 V {row.Before}.", """
                    INVOKE K "NEW" RETURNING O.
                    INVOKE O "TAKE" USING V.
                    INVOKE O "GIVE" RETURNING V.
                """).Replace("REPOSITORY.", row.Config + "\nREPOSITORY.", StringComparison.Ordinal);
            Deploy(dir, [(K, ClassK(row.Before, row.Config)), (Program, client)], edition, backend);
            Assert.Equal((0, "START|TOOK|GAVE|END 0001", ""), Run(dir));
            Deploy(dir, [(K, ClassK(row.After, row.ConfigAfter))], edition, backend);
            var (exit, displayed, stderr) = Run(dir);
            Assert.Equal((0, ""), (exit, stderr));
            string[] lines = displayed.Split('|');
            // COBOL-2002 binds a method by its name (§2002:9.3.5), so a group and an item of its length, which conform, are one method there.
            if (row.Takes is { } takes) Assert.Equal(takes || edition == 2002 && row.Gives == true ? "TOOK" : "EC-OO-METHOD", lines[1]);
            if (row.Gives is { } gives) Assert.Equal(gives ? "GAVE" : "EC-OO-METHOD", lines[2]);
            Assert.Equal("END 0001", lines[3]);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Takes(string using_, string item = "PIC 9(4)", string more = "") => Class("K", "BASE", "CLASS BASE", "", $"""
        METHOD-ID. TAKE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 V {item}.
        {more}
        PROCEDURE DIVISION USING {using_}.
            DISPLAY "TOOK".
        END METHOD TAKE.
        """);

    /// <summary>The number of the parameters, how each is passed and whether it can be omitted (§2023:9.3.6 match rules 1, 3 a), 3 b) and 5 a)).</summary>
    [Theory]
    [InlineData("BY REFERENCE V", "BY VALUE V", "", "V", false)]
    [InlineData("BY VALUE V", "BY REFERENCE V", "", "BY VALUE V", false)]
    [InlineData("OPTIONAL V", "V", "", "OMITTED", false)]
    [InlineData("V", "V W", "01 W PIC 9(4).", "V", false)]
    [InlineData("V", "BY REFERENCE V", "", "V", true)]
    public void HowAParameterIsPassed_IsPartOfTheDescription(string before, string after, string more, string argument, bool found)
    {
        foreach (var (edition, backend) in new[] { (2023, BackendId.CSharp), (2002, BackendId.CilCecil), (2014, BackendId.CilSrm) })
        {
            string dir = ScratchDirectory.Create("redescribed-mode");
            try
            {
                string client = Client("CLASS K", "01 O OBJECT REFERENCE K.\n01 V PIC 9(4) VALUE 7.", $"    INVOKE K \"NEW\" RETURNING O.\n    INVOKE O \"TAKE\" USING {argument}.");
                Deploy(dir, [(K, Takes(before)), (Program, client)], edition, backend);
                Assert.Equal((0, "START|TOOK|END 0001", ""), Run(dir));
                Deploy(dir, [(K, Takes(after, more: more))], edition, backend);
                Assert.Equal((0, $"START|{(found ? "TOOK" : "EC-OO-METHOD")}|END 0001", ""), Run(dir));
            }
            finally { ScratchDirectory.Remove(dir); }
        }
    }

    private static string Give(string name, string item, string text, string attributes = "") => $"""
        METHOD-ID. {name}{attributes}.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R {item}.
        PROCEDURE DIVISION RETURNING R.
            DISPLAY "{text}".
            MOVE 5 TO R.
        END METHOD {name}.

        """;

    private static string InterfaceI(string item) => $"""
        IDENTIFICATION DIVISION.
        INTERFACE-ID. I.
        PROCEDURE DIVISION.
        METHOD-ID. GIVE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R {item}.
        PROCEDURE DIVISION RETURNING R.
        END METHOD GIVE.
        END INTERFACE I.

        """;

    private sealed record Way((string Name, string Source)[] Modules, string Client, string Complete, (string Name, string Source)[] Changed, string Displayed);

    private const string Before = "PIC 9(4)", After = "PIC 9(2)V99";

    /// <summary>A factory method that returns an object reference of the description <paramref name="before"/>, and of <paramref name="after"/> when it is compiled again.</summary>
    private static Way Made(string before, string after)
    {
        static string Maker(string description) => Class("K", "BASE", "CLASS BASE CLASS K", $"""
            METHOD-ID. MAKE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R OBJECT REFERENCE {description}.
            PROCEDURE DIVISION RETURNING R.
                DISPLAY "MADE".
                SET R TO NULL.
            END METHOD MAKE.
            """, "");
        return new([(K, Maker(before))], Client("CLASS K", $"01 R OBJECT REFERENCE {before.Replace("ACTIVE-CLASS", "K", StringComparison.Ordinal)}.", "    INVOKE K \"MAKE\" RETURNING R."),
            "MADE|END 0001", [(K, Maker(after))], "EC-OO-METHOD|END 0001");
    }

    /// <summary>Each way an invocation reaches a method of another module.</summary>
    private static readonly Dictionary<string, Way> Ways = new()
    {
        ["a factory method, by INVOKE and in line"] = new([(K, Class("K", "BASE", "CLASS BASE", Give("GIVE", Before, "K"), ""))], Client("CLASS K", "", """
                INVOKE K "GIVE" RETURNING A.
                COMPUTE A = 1 + K :: "GIVE".
            """), "K|K|END 0006", [(K, Class("K", "BASE", "CLASS BASE", Give("GIVE", After, "K"), ""))], "EC-OO-METHOD|EC-OO-METHOD|END 0001"),

        ["a property"] = new([(K, Class("K", "BASE", "CLASS BASE", "", "", data: $"DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 P {Before} PROPERTY VALUE 3."))],
            Client("CLASS K PROPERTY P", "01 O OBJECT REFERENCE K.", """
                INVOKE K "NEW" RETURNING O.
                MOVE P OF O TO A.
                MOVE 8 TO P OF O.
            """), "END 0003", [(K, Class("K", "BASE", "CLASS BASE", "", "", data: $"DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 P {After} PROPERTY VALUE 3."))], "EC-OO-METHOD|EC-OO-METHOD|END 0001"),

        // §2023:9.3.8.2.3 rule 5 d): the phrase is in both descriptions or they do not conform.
        ["a method that returned ACTIVE-CLASS"] = Made("ACTIVE-CLASS", "K"),
        ["a method that returns ACTIVE-CLASS now"] = Made("K", "ACTIVE-CLASS"),
        ["a method that returned the factory of ACTIVE-CLASS"] = Made("FACTORY OF ACTIVE-CLASS", "FACTORY OF K"),
        ["a method that returns ACTIVE-CLASS and not its factory"] = Made("FACTORY OF ACTIVE-CLASS", "ACTIVE-CLASS"),

        ["an inherited method"] = new([(K, Class("K", "BASE", "CLASS BASE", "", Give("GIVE", Before, "K"))), ("P8495S", Class("S", "K", "CLASS K", "", Method("OWN", "DISPLAY \"OWN\".")))],
            Client("CLASS S", "01 O OBJECT REFERENCE S.", """
                INVOKE S "NEW" RETURNING O.
                INVOKE O "GIVE" RETURNING A.
                INVOKE O "OWN".
            """), "K|OWN|END 0005", [(K, Class("K", "BASE", "CLASS BASE", "", Give("GIVE", After, "K")))], "EC-OO-METHOD|OWN|END 0001"),

        // The search begins in the class of the object (§2023:9.3.6), whose own method still matches.
        ["the method that the class of the object overrides"] = new([(K, Class("K", "BASE", "CLASS BASE", "", Give("GIVE", Before, "K"))), ("P8495S", Class("S", "K", "CLASS K", "", Give("GIVE", Before, "S", " OVERRIDE")))],
            Client("CLASS K CLASS S", "01 O OBJECT REFERENCE K.\n01 Q OBJECT REFERENCE S.", """
                INVOKE S "NEW" RETURNING Q.
                SET O TO Q.
                INVOKE O "GIVE" RETURNING A.
                INVOKE K "NEW" RETURNING O.
                INVOKE O "GIVE" RETURNING A.
            """), "S|K|END 0005", [(K, Class("K", "BASE", "CLASS BASE", "", Give("GIVE", After, "K")))], "S|EC-OO-METHOD|END 0005"),

        ["SUPER"] = new([(K, Class("K", "BASE", "CLASS BASE", "", Give("GIVE", Before, "K")))], Client("CLASS S", "01 O OBJECT REFERENCE S.", """
                INVOKE S "NEW" RETURNING O.
                INVOKE O "GIVE" RETURNING A.
            """, ">>TURN EC-OO CHECKING ON\n" + Class("S", "K", "CLASS K", "", """
                METHOD-ID. GIVE OVERRIDE.
                DATA DIVISION.
                LINKAGE SECTION.
                01 R PIC 9(4).
                PROCEDURE DIVISION RETURNING R.
                DECLARATIVES.
                E SECTION.
                    USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
                E-P.
                    DISPLAY "IN S " FUNCTION EXCEPTION-STATUS.
                    RESUME AT NEXT STATEMENT.
                END DECLARATIVES.
                M SECTION.
                M-P.
                    MOVE 1 TO R.
                    INVOKE SUPER "GIVE" RETURNING R.
                END METHOD GIVE.
                """)), "K|END 0005", [(K, Class("K", "BASE", "CLASS BASE", "", Give("GIVE", After, "K")))], "IN S EC-OO-METHOD|END 0001"),

        // The class still implements the interface it was compiled with, so an invocation compiled with that one finds the method, and its own does.
        ["a prototype of an interface, and the class that implements it"] = new([("P8495I", InterfaceI(Before)), (K, Class("K", "BASE", "CLASS BASE INTERFACE I", "", Give("GIVE", Before, "K"), " IMPLEMENTS I."))],
            Client("CLASS K INTERFACE I", "01 O OBJECT REFERENCE K.\n01 Y OBJECT REFERENCE I.", """
                INVOKE K "NEW" RETURNING O.
                SET Y TO O.
                INVOKE Y "GIVE" RETURNING A.
                INVOKE O "GIVE" RETURNING A.
            """), "K|K|END 0005", [("P8495I", InterfaceI(After))], "K|K|END 0005"),

        ["a prototype of an interface and the method that implements it"] = new([("P8495I", InterfaceI(Before)), (K, Class("K", "BASE", "CLASS BASE INTERFACE I", "", Give("GIVE", Before, "K"), " IMPLEMENTS I."))],
            Client("CLASS K INTERFACE I", "01 O OBJECT REFERENCE K.\n01 Y OBJECT REFERENCE I.", """
                INVOKE K "NEW" RETURNING O.
                SET Y TO O.
                INVOKE Y "GIVE" RETURNING A.
            """), "K|END 0005", [("P8495I", InterfaceI(After)), (K, Class("K", "BASE", "CLASS BASE INTERFACE I", "", Give("GIVE", After, "K"), " IMPLEMENTS I."))], "EC-OO-METHOD|END 0001"),

        // The interface is compiled again and the client with it; the class is not, and its method does not match the prototype.
        ["a prototype of the interface that the invocation names, the class not compiled again"] = new([("P8495I", InterfaceI(Before)), (K, Class("K", "BASE", "CLASS BASE INTERFACE I", "", Give("GIVE", Before, "K"), " IMPLEMENTS I.")),
                ("P8495J", InterfaceI(Before))], Client("CLASS K INTERFACE I", "01 O OBJECT REFERENCE K.\n01 Y OBJECT REFERENCE I.", """
                INVOKE K "NEW" RETURNING O.
                SET Y TO O.
                INVOKE Y "GIVE" RETURNING A.
            """), "K|END 0005", [("P8495I", InterfaceI("PIC 9(5)")), (Program, Client("CLASS K INTERFACE I", "01 O OBJECT REFERENCE K.\n01 Y OBJECT REFERENCE I.\n01 B PIC 9(5) VALUE 2.", """
                INVOKE K "NEW" RETURNING O.
                SET Y TO O.
                INVOKE Y "GIVE" RETURNING B.
                DISPLAY B.
            """))], "EC-OO-METHOD|00002|END 0001"),
    };

    public static TheoryData<string, int, BackendId> WayRuns()
    {
        var runs = new TheoryData<string, int, BackendId>();
        foreach (string name in Ways.Keys)
        {
            runs.Add(name, 2023, BackendId.CSharp);
            runs.Add(name, 2002, BackendId.CilCecil);
            runs.Add(name, 2014, BackendId.CilSrm);
        }
        return runs;
    }

    [Theory]
    [MemberData(nameof(WayRuns))]
    public void HoweverTheInvocationReachesTheMethod_TheDescriptionIsAsked(string name, int edition, BackendId backend)
    {
        var way = Ways[name];
        string dir = ScratchDirectory.Create("redescribed-way");
        try
        {
            Deploy(dir, [.. way.Modules, (Program, way.Client)], edition, backend);
            Assert.Equal((0, "START|" + way.Complete, ""), Run(dir));
            Deploy(dir, way.Changed, edition, backend);
            Assert.Equal((0, "START|" + way.Displayed, ""), Run(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A class made by EXPANDS describes a parameter with the actual class (§2023:9.3.12), so the method is the one of that description.</summary>
    [Theory]
    [InlineData(BackendId.CSharp)]
    [InlineData(BackendId.CilCecil)]
    [InlineData(BackendId.CilSrm)]
    public void AMethodOfAnExpansion_IsDescribedWithTheActualClass(BackendId backend)
    {
        static string Skeleton(string item) => Class("HOLD", "BASE", "CLASS BASE CLASS ELEM", "", $"""
            METHOD-ID. PUTIT.
            DATA DIVISION.
            LINKAGE SECTION.
            01 E OBJECT REFERENCE ELEM.
            01 N {item}.
            PROCEDURE DIVISION USING E N.
                DISPLAY "PUT".
            END METHOD PUTIT.
            """).Replace("INHERITS FROM BASE.", "INHERITS FROM BASE USING ELEM.");
        string elem = Class("EL", "BASE", "CLASS BASE", "", Method("SHOW", "DISPLAY \"EL\"."));
        string client = Client("CLASS EL CLASS HOLD CLASS HOLD-BOX EXPANDS HOLD USING EL", "01 X OBJECT REFERENCE HOLD-BOX.\n01 Q OBJECT REFERENCE EL.", """
                INVOKE HOLD-BOX "NEW" RETURNING X.
                INVOKE X "PUTIT" USING Q A.
            """);
        string dir = ScratchDirectory.Create("redescribed-expansion"), other = ScratchDirectory.Create("redescribed-expansion-other");
        try
        {
            Deploy(dir, [(K, elem + Skeleton(Before)), (Program, client)], 2023, backend);
            Assert.Equal((0, "START|PUT|END 0001", ""), Run(dir));
            Deploy(other, [(K, elem + Skeleton(After)), (Program, client.Replace("01 A PIC 9(4)", "01 A PIC 9(2)V99"))], 2023, backend);
            File.Copy(Path.Combine(other, "HOLD-BOX.dll"), Path.Combine(dir, "HOLD-BOX.dll"), overwrite: true);
            Assert.Equal((0, "START|EC-OO-METHOD|END 0001", ""), Run(dir));
        }
        finally
        {
            ScratchDirectory.Remove(dir);
            ScratchDirectory.Remove(other);
        }
    }
}
