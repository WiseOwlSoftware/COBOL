// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Editions;

/// <summary>How the compiler treats the source form a <see cref="NonstandardExtension"/> row names.</summary>
public enum ExtensionSupport
{
    /// <summary>Accepted at every edition: the construct compiles and runs, and the §2023:4.2.10 warning mechanism
    /// (<c>--flag-extensions</c>, COBOL2894) names each use at every edition whose text does not define it
    /// (<see cref="NonstandardExtension.StandardFrom"/>). This is a claimed extension: the one
    /// <c>docs/conformance</c> §3.2 must identify.</summary>
    Accepted,

    /// <summary>Recognized and refused by name: the words are reserved (§2023:4.2.10 permits added reserved words, and
    /// requires the documentation to specify them) so the vendor construct can be refused with a named diagnostic
    /// rather than mis-parsed as user words, but no support is claimed. The row exists to document the reserved
    /// words, never to flag a use: a refused construct is already an error.</summary>
    RefusedByName,
}

/// <summary>
/// One nonstandard extension this implementation recognizes: a row of the §2023:4.2.10 register
/// (<see cref="NonstandardExtensionRegister"/>). ISO/IEC 1989:2023 §2023:4.2.10 asks three things of an
/// implementation that has extensions, and this record is the one place all three are answered:
/// <list type="bullet">
/// <item>"Documentation associated with an implementation shall identify nonstandard extensions for which support is
/// claimed and shall specify any reserved words added for nonstandard extensions", <c>docs/conformance</c> §3.2 is
/// rendered by hand from these rows and held equal to them by <c>NonstandardExtensionRegisterDriftTests</c>, and
/// <see cref="ReservedWords"/> is held equal to <c>cobol-words.json</c>'s <c>extensionReserved</c>;</item>
/// <item>"An implementation shall provide a warning mechanism that optionally may be invoked by the user at compile
/// time to indicate use of a nonstandard extension in a compilation group", <c>--flag-extensions</c>, read by the one
/// binder seam <c>EditionContext.Extension</c>;</item>
/// <item>"This warning mechanism shall flag only extensions that are syntactically distinguishable",
/// <see cref="Distinguishable"/>: an extension that is a property of how the compiler is invoked rather than of the
/// source text (<c>--source-format auto</c>) is documented here and never flagged.</item>
/// </list>
/// A new extension is a row, never a bespoke decision: a usage spelling joins <see cref="Spellings"/> and the one
/// <c>UsageKeywords.ParseUsage</c> funnel flags it with no edit; a statement or phrase gets one
/// <c>EditionContext.Extension(ExtensionIds.X, …)</c> call at the one place its binder accepts it, and the drift test
/// refuses a <see cref="ExtensionSupport.Accepted"/> row that nothing in the compiler references.
/// </summary>
/// <param name="Id">The stable kebab-case id (<see cref="ExtensionIds"/> carries each as a constant).</param>
/// <param name="Display">The extension as a user would name it.</param>
/// <param name="Support">Whether the construct is accepted (a claimed extension) or only recognized and refused.</param>
/// <param name="Origin">Where the construct comes from, the dialect whose programs are written to it.</param>
/// <param name="Standard">The standard construct that does the same job, or the reason there is none; what a user
/// writes to leave the extension.</param>
/// <param name="Distinguishable">§2023:4.2.10's "syntactically distinguishable": true when the compilation group's TEXT
/// shows the extension. False means documented, never flagged.</param>
/// <param name="Spellings">The USAGE spellings (upper case) the usage funnel recognizes this extension by; empty for
/// every row that is not a usage.</param>
/// <param name="ReservedWords">The words this implementation reserves at every edition on this row's account
/// (§2023:4.2.10: "reserved words added for nonstandard extensions").</param>
/// <param name="StandardFrom">The first edition whose text defines the construct, from which it is standard and no
/// extension: a comment line before the IDENTIFICATION DIVISION header breaks §1985:IV.7.2.4 alone, and COBOL-2002 allows a
/// comment line as any line of a compilation group (§2002:6.2.6.1 p1). Null for a construct no edition defines.</param>
/// <param name="Standard1985"><paramref name="Standard"/> as COBOL-85 states it, or null where 1985 has no such construct:
/// the 2002 text is given there, or <paramref name="Standard"/> when that is null too.</param>
/// <param name="Standard2002"><paramref name="Standard"/> citing the clauses of the 2002 text, or null when it cites no
/// edition's clause.</param>
/// <param name="Standard2014"><paramref name="Standard"/> citing the clauses of the 2014 text, or null when it cites no
/// edition's clause.</param>
public sealed record NonstandardExtension(
    string Id, string Display, ExtensionSupport Support, string Origin, string Standard, bool Distinguishable,
    IReadOnlyList<string> Spellings, IReadOnlyList<string> ReservedWords, int? StandardFrom = null,
    string? Standard1985 = null, string? Standard2002 = null, string? Standard2014 = null)
{
    /// <summary><see cref="Standard"/> as the edition in force states it: a citation of 2023's text is the
    /// 2002 or 2014 clause there, and at COBOL-85 the 1985 construct, or the edition that introduced one where 1985 has none.
    /// A row whose form cites no edition's clause gives one text for all.</summary>
    public string StandardAt(EditionInfo edition) =>
        edition.Choose(Standard1985 ?? Standard2002 ?? Standard, Standard, Standard2002, Standard2014);

    /// <summary>Whether the construct is an extension at <paramref name="edition"/>: always, unless the edition's text defines
    /// it (<see cref="StandardFrom"/>).</summary>
    public bool IsExtensionAt(int edition) => StandardFrom is not { } from || edition < from;
}

/// <summary>The id of every <see cref="NonstandardExtension"/> row, as a constant a use site can name, so a call is
/// a compile-checked reference and the drift test can find every one by text.</summary>
public static class ExtensionIds
{
    public const string UsageComp1 = "usage-comp-1";
    public const string UsageComp2 = "usage-comp-2";
    public const string UsageComp3 = "usage-comp-3";
    public const string UsageComp4 = "usage-comp-4";
    public const string UsageComp5 = "usage-comp-5";
    public const string UsageCompX = "usage-comp-x";
    public const string UsageCInteger = "usage-c-integer";
    public const string UsageProcedurePointer = "usage-procedure-pointer";
    public const string GobackReturning = "goback-returning";
    public const string ExitProgramReturning = "exit-program-returning";
    public const string ReturnCode = "return-code";
    public const string Tally = "tally";
    public const string StopRunValue = "stop-run-value";
    public const string LengthOf = "length-of";
    public const string DeviceNameWithoutSpecialNames = "device-name-without-special-names";
    public const string AcceptFromEnvironment = "accept-from-environment";
    public const string SetProgramPointerToEntry = "set-program-pointer-to-entry";
    public const string SourceFormatAuto = "source-format-auto";
    public const string VendorStatementWords = "vendor-statement-words";
    public const string CommentLineBeforeIdentificationHeader = "comment-line-before-identification-header";
    public const string RecordingMode = "recording-mode";
    public const string BlockContainsZero = "block-contains-zero";
    public const string Level78Constant = "level-78-constant";
    public const string IdDivision = "id-division";
    public const string BritishSpelling = "british-spelling";
    public const string FunctionConcatenate = "function-concatenate";
    public const string FunctionHex = "function-hex";
    public const string FunctionModule = "function-module";
    public const string FunctionStoredCharLength = "function-stored-char-length";
    public const string FunctionSubstituteCase = "function-substitute-case";
    public const string ListingControlLine = "listing-control-line";
    public const string CompilerOptionLine = "compiler-option-line";
    public const string AssignDynamic = "assign-dynamic";
    public const string AssignExternal = "assign-external";
    public const string AcceptOmitted = "accept-omitted";
    public const string SortReturn = "sort-return";
    public const string PerformForever = "perform-forever";
    public const string CallStatic = "call-static";
    public const string CallGiving = "call-giving";
    public const string CallReturningOmitted = "call-returning-omitted";
    public const string InspectTrailing = "inspect-trailing";
    public const string RelationEquals = "relation-equals";
    public const string SetEnvironment = "set-environment";
    public const string SetOptionLine = "set-option-line";
    public const string PositionedDisplay = "positioned-display";
    public const string PositionedAccept = "positioned-accept";
}

/// <summary>
/// The §2023:4.2.10 register: every nonstandard extension this implementation recognizes, as data. See
/// <see cref="NonstandardExtension"/> for the three obligations it answers. Held equal to its documentation and to
/// the reserved-word table by <c>NonstandardExtensionRegisterDriftTests</c>.
/// <para><b>What is not a row, and why.</b> The §2023:4.2.10 class-3 behaviours with a standard default and an
/// implementor-defined selector (<c>--sign-encoding</c>, §2023:13.18.52.4 GR4/GR5, implementor latitude, not an
/// extension) and the constructs <c>--permissive</c> accepts (each a violation of a standard rule that the user opts
/// into and that is flagged, unconditionally, by its own named warning through <c>EditionContext.Removed</c>, the
/// §2023:4.2.10 warning mechanism for them already). A row is a construct that is accepted <i>silently</i>, or an option
/// that changes what the source means.</para>
/// </summary>
public static class NonstandardExtensionRegister
{
    /// <summary>The name of the <see cref="ExtensionIds.ReturnCode"/> register, which no entry of a program declares.</summary>
    public const string ReturnCodeRegister = "RETURN-CODE";

    /// <summary>The name of the <see cref="ExtensionIds.SortReturn"/> register, which no entry of a program declares.</summary>
    public const string SortReturnRegister = "SORT-RETURN";

    /// <summary>The name of the <see cref="ExtensionIds.Tally"/> register, which no entry of a program declares.</summary>
    public const string TallyRegister = "TALLY";

    private const string MainframeAndGnu = "IBM Enterprise COBOL and GnuCOBOL";
    private const string MainframeAndMicroFocus = "IBM Enterprise COBOL and Micro Focus";
    private const string MainframeAndMicroFocusAndGnu = "IBM Enterprise COBOL, Micro Focus and GnuCOBOL";

    private static NonstandardExtension Usage(string id, string display, string standard, string n,
        string standard1985, string standard2002, string standard2014) => new(
        id, display, ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu, standard, Distinguishable: true,
        Spellings: [$"COMP-{n}", $"COMPUTATIONAL-{n}"], ReservedWords: [$"COMP-{n}", $"COMPUTATIONAL-{n}"],
        Standard1985: standard1985, Standard2002: standard2002, Standard2014: standard2014);

    /// <summary>Every row, in the order <c>docs/conformance</c> §3.2 lists them.</summary>
    public static readonly IReadOnlyList<NonstandardExtension> Entries =
    [
        Usage(ExtensionIds.UsageComp1, "USAGE COMP-1 / COMPUTATIONAL-1 (single-precision floating point)",
            "USAGE FLOAT-SHORT (ISO §2023:13.18.60.4 GR13)", "1",
            "none in COBOL-85; COBOL-2002 adds USAGE FLOAT-SHORT (ISO §2002:13.16.58.3 GR12)",
            "USAGE FLOAT-SHORT (ISO §2002:13.16.58.3 GR12)", "USAGE FLOAT-SHORT (ISO §2014:13.18.60.3 GR12)"),
        Usage(ExtensionIds.UsageComp2, "USAGE COMP-2 / COMPUTATIONAL-2 (double-precision floating point)",
            "USAGE FLOAT-LONG (ISO §2023:13.18.60.4 GR13)", "2",
            "none in COBOL-85; COBOL-2002 adds USAGE FLOAT-LONG (ISO §2002:13.16.58.3 GR12)",
            "USAGE FLOAT-LONG (ISO §2002:13.16.58.3 GR12)", "USAGE FLOAT-LONG (ISO §2014:13.18.60.3 GR12)"),
        Usage(ExtensionIds.UsageComp3, "USAGE COMP-3 / COMPUTATIONAL-3 (packed decimal)",
            "USAGE PACKED-DECIMAL (ISO §2023:13.18.60.4)", "3",
            "USAGE PACKED-DECIMAL (§1985:VI.5.14)", "USAGE PACKED-DECIMAL (ISO §2002:13.16.58.3)",
            "USAGE PACKED-DECIMAL (ISO §2014:13.18.60.3)"),
        Usage(ExtensionIds.UsageComp4, "USAGE COMP-4 / COMPUTATIONAL-4 (binary)",
            "USAGE BINARY, or COMP / COMPUTATIONAL, which ISO §2023:13.18.60.3 SR6 defines as the abbreviation", "4",
            "USAGE BINARY (§1985:VI.5.14)",
            "USAGE BINARY, or COMP / COMPUTATIONAL, which ISO §2002:13.16.58.2 SR5 defines as the abbreviation",
            "USAGE BINARY, or COMP / COMPUTATIONAL, which ISO §2014:13.18.60.2 SR6 defines as the abbreviation"),
        Usage(ExtensionIds.UsageComp5, "USAGE COMP-5 / COMPUTATIONAL-5 (native binary)",
            "the fixed-width USAGE BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE (ISO §2023:13.18.60.4)", "5",
            "none in COBOL-85; COBOL-2002 adds the fixed-width USAGE BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE "
            + "(ISO §2002:13.16.58.3)",
            "the fixed-width USAGE BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE (ISO §2002:13.16.58.3)",
            "the fixed-width USAGE BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE (ISO §2014:13.18.60.3)"),
        new(ExtensionIds.UsageCompX, "USAGE COMP-X / COMPUTATIONAL-X (binary of as many bytes as the PICTURE says)", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "USAGE BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE UNSIGNED (ISO §2023:13.18.60.4 GR12)", Distinguishable: true,
            Spellings: ["COMP-X", "COMPUTATIONAL-X"], ReservedWords: [],
            Standard1985: "USAGE BINARY with a numeric PICTURE (§1985:VI.5.14.4)",
            Standard2002: "USAGE BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE UNSIGNED (ISO §2002:13.16.58.3 GR11)",
            Standard2014: "USAGE BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE UNSIGNED (ISO §2014:13.18.60.3 GR11)"),
        new(ExtensionIds.UsageCInteger,
            "USAGE SIGNED-SHORT, UNSIGNED-SHORT, SIGNED-INT, UNSIGNED-INT, SIGNED-LONG, UNSIGNED-LONG, BINARY-INT, BINARY-LONG-LONG, BINARY-C-LONG (integers of the C language)",
            ExtensionSupport.Accepted, "GnuCOBOL", "USAGE BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE, SIGNED or UNSIGNED (ISO §2023:13.18.60.4 GR12)",
            Distinguishable: true,
            Spellings: ["SIGNED-SHORT", "UNSIGNED-SHORT", "SIGNED-INT", "UNSIGNED-INT", "SIGNED-LONG", "UNSIGNED-LONG", "BINARY-INT", "BINARY-LONG-LONG", "BINARY-C-LONG"],
            ReservedWords: [],
            Standard1985: "USAGE BINARY with a numeric PICTURE (§1985:VI.5.14.4)",
            Standard2002: "USAGE BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE, SIGNED or UNSIGNED (ISO §2002:13.16.58.3 GR11)",
            Standard2014: "USAGE BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE, SIGNED or UNSIGNED (ISO §2014:13.18.60.3 GR11)"),
        new(ExtensionIds.UsageProcedurePointer, "USAGE PROCEDURE-POINTER", ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu,
            "USAGE PROGRAM-POINTER (ISO §2023:13.18.60.4 GR24)", Distinguishable: true, Spellings: ["PROCEDURE-POINTER"], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2002 adds USAGE PROGRAM-POINTER (ISO §2002:13.16.58.3 GR16)",
            Standard2002: "USAGE PROGRAM-POINTER (ISO §2002:13.16.58.3 GR16)", Standard2014: "USAGE PROGRAM-POINTER (ISO §2014:13.18.60.3 GR23)"),
        new(ExtensionIds.GobackReturning, "GOBACK RETURNING / GIVING value", ExtensionSupport.Accepted,
            "GnuCOBOL and Micro Focus",
            "move the value to the RETURNING item of the PROCEDURE DIVISION header, then GOBACK; with no such item "
            + "the value is RETURN-CODE's, the main program's exit status (ISO §2023:14.9.18.2 has no RETURNING phrase)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            // GOBACK is COBOL-2002's: COBOL-85 names the edition that introduced it.
            Standard2002: "move the value to the RETURNING item of the PROCEDURE DIVISION header, then GOBACK; with no such item "
            + "the value is RETURN-CODE's, the main program's exit status (ISO §2002:14.8.17.1 has no RETURNING phrase)",
            Standard2014: "move the value to the RETURNING item of the PROCEDURE DIVISION header, then GOBACK; with no such item "
            + "the value is RETURN-CODE's, the main program's exit status (ISO §2014:14.9.17.1 has no RETURNING phrase)"),
        new(ExtensionIds.ExitProgramReturning, "EXIT PROGRAM RETURNING / GIVING value", ExtensionSupport.Accepted,
            "GnuCOBOL and Micro Focus",
            "move the value to the RETURNING item of the PROCEDURE DIVISION header, then EXIT PROGRAM; with no such item "
            + "the value is RETURN-CODE's (ISO §2023:14.9.14.2 has no RETURNING phrase)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85, whose EXIT PROGRAM returns no value (§1985:X.5.4.2): store the value in an item of the USING phrase",
            Standard2002: "move the value to the RETURNING item of the PROCEDURE DIVISION header, then EXIT PROGRAM; with no such item "
            + "the value is RETURN-CODE's (ISO §2002:14.8.13.1 has no RETURNING phrase)",
            Standard2014: "move the value to the RETURNING item of the PROCEDURE DIVISION header, then EXIT PROGRAM; with no such item "
            + "the value is RETURN-CODE's (ISO §2014:14.9.13.1 has no RETURNING phrase)"),
        new(ExtensionIds.ReturnCode, "the special register RETURN-CODE", ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu,
            "STOP RUN WITH NORMAL STATUS value for the exit status (ISO §2023:14.9.42.2), and the RETURNING item of a CALL for a value a called program "
            + "gives its caller (ISO §2023:14.9.4.2)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2002 adds STOP RUN WITH NORMAL STATUS value (ISO §2002:14.8.38.1) and CALL ... RETURNING "
            + "(ISO §2002:14.8.4.1)",
            Standard2002: "STOP RUN WITH NORMAL STATUS value for the exit status (ISO §2002:14.8.38.1), and the RETURNING item of a CALL for a value a called "
            + "program gives its caller (ISO §2002:14.8.4.1)",
            Standard2014: "STOP RUN WITH NORMAL STATUS value for the exit status (ISO §2014:14.9.38.1), and the RETURNING item of a CALL for a value a called "
            + "program gives its caller (ISO §2014:14.9.4.1)"),
        new(ExtensionIds.Tally, "the special register TALLY", ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu,
            "declare the counter: 01 TALLY GLOBAL PICTURE 9(5) USAGE BINARY VALUE ZERO", Distinguishable: true, Spellings: [], ReservedWords: []),
        new(ExtensionIds.StopRunValue, "STOP RUN with a value: STOP RUN 4, STOP RUN RETURNING / GIVING value", ExtensionSupport.Accepted,
            "GnuCOBOL and Micro Focus",
            "STOP RUN WITH NORMAL STATUS value (ISO §2023:14.9.42.2)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2002 adds STOP RUN WITH NORMAL STATUS value (ISO §2002:14.8.38.1)",
            Standard2002: "STOP RUN WITH NORMAL STATUS value (ISO §2002:14.8.38.1)",
            Standard2014: "STOP RUN WITH NORMAL STATUS value (ISO §2014:14.9.38.1)"),
        new(ExtensionIds.LengthOf, "LENGTH OF identifier (its size in bytes)", ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu,
            "FUNCTION BYTE-LENGTH (identifier) (ISO §2023:15.14.2)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2002 adds FUNCTION BYTE-LENGTH (identifier) (ISO §2002:15.12.1)",
            Standard2002: "FUNCTION BYTE-LENGTH (identifier) (ISO §2002:15.12.1)",
            Standard2014: "FUNCTION BYTE-LENGTH (identifier) (ISO §2014:15.13.1)"),
        new(ExtensionIds.DeviceNameWithoutSpecialNames, "ACCEPT FROM / DISPLAY UPON a device-name that SPECIAL-NAMES does not name", ExtensionSupport.Accepted,
            MainframeAndMicroFocusAndGnu,
            "SPECIAL-NAMES. device-name IS mnemonic-name (ISO §2023:12.3.7.2), and the mnemonic-name in the statement",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "SPECIAL-NAMES. device-name IS mnemonic-name (§1985:VI.4.5.2), and the mnemonic-name in the statement",
            Standard2002: "SPECIAL-NAMES. device-name IS mnemonic-name (ISO §2002:12.2.6.1), and the mnemonic-name in the statement",
            Standard2014: "SPECIAL-NAMES. device-name IS mnemonic-name (ISO §2014:12.3.6.1), and the mnemonic-name in the statement"),
        new(ExtensionIds.AcceptFromEnvironment, "ACCEPT FROM ENVIRONMENT name, and [NOT] ON EXCEPTION of an environment or command-line device", ExtensionSupport.Accepted,
            "GnuCOBOL and Micro Focus",
            "none: the standard has no access to the environment or the command line (ISO §2023:14.9.1.2)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none: the standard has no access to the environment or the command line (§1985:VI.6.5.2)",
            Standard2002: "none: the standard has no access to the environment or the command line (ISO §2002:14.8.1.1)",
            Standard2014: "none: the standard has no access to the environment or the command line (ISO §2014:14.9.1.1)"),
        new(ExtensionIds.SetProgramPointerToEntry, "SET program-pointer TO ENTRY literal-or-identifier",
            ExtensionSupport.Accepted, "IBM Enterprise COBOL and Micro Focus",
            "SET program-pointer TO ADDRESS OF PROGRAM program-name (ISO §2023:14.9.39.2 Format 9, §2023:8.4.3.13)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard2002: "SET program-pointer TO ADDRESS OF PROGRAM program-name (ISO §2002:14.8.35.1 Format 8, §2002:8.4.2.12)",
            Standard2014: "SET program-pointer TO ADDRESS OF PROGRAM program-name (ISO §2014:14.9.35.1 Format 9, §2014:8.4.2.13)"),
        new(ExtensionIds.SourceFormatAuto, "--source-format auto (reference-format detection)",
            ExtensionSupport.Accepted, "this implementation",
            "state the format: --source-format fixed or free, or a >>SOURCE FORMAT directive (ISO §2023:7.3.24.3)",
            Distinguishable: false, Spellings: [], ReservedWords: [],
            Standard2002: "state the format: --source-format fixed or free, or a >>SOURCE FORMAT directive (ISO §2002:7.2.18.2)",
            Standard2014: "state the format: --source-format fixed or free, or a >>SOURCE FORMAT directive (ISO §2014:7.3.19.2)"),
        new(ExtensionIds.CommentLineBeforeIdentificationHeader,
            "a comment line before the IDENTIFICATION DIVISION header (COBOL-85, where a comment line follows that header)",
            ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu,
            "write the comment line after the IDENTIFICATION DIVISION header (§1985:IV.7.2.4 p1); from COBOL-2002 a comment line "
            + "may be written as any line of a compilation group (§2002:6.2.6.1 p1)",
            Distinguishable: true, Spellings: [], ReservedWords: [], StandardFrom: 2002),
        new(ExtensionIds.RecordingMode, "the RECORDING MODE clause of a file description entry", ExtensionSupport.Accepted,
            MainframeAndGnu,
            "RECORD CONTAINS integer CHARACTERS for records of one length, RECORD IS VARYING IN SIZE for records of several (ISO §2023:13.18.43)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "RECORD CONTAINS integer CHARACTERS for records of one length, RECORD IS VARYING IN SIZE for records of several (§1985:VII.3.8)",
            Standard2002: "RECORD CONTAINS integer CHARACTERS for records of one length, RECORD IS VARYING IN SIZE for records of several (ISO §2002:13.16.41)",
            Standard2014: "RECORD CONTAINS integer CHARACTERS for records of one length, RECORD IS VARYING IN SIZE for records of several (ISO §2014:13.18.43)"),
        new(ExtensionIds.BlockContainsZero, "BLOCK CONTAINS 0 (the operating environment chooses the size of a block)", ExtensionSupport.Accepted,
            MainframeAndGnu, "leave the BLOCK CONTAINS clause out", Distinguishable: true, Spellings: [], ReservedWords: []),
        new(ExtensionIds.Level78Constant, "a level-number 78 entry (78 name VALUE value)", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "the constant entry, 01 constant-name CONSTANT AS value (ISO §2023:13.10)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2002 adds the constant entry, 01 constant-name CONSTANT AS value (ISO §2002:13.9)",
            Standard2002: "the constant entry, 01 constant-name CONSTANT AS value (ISO §2002:13.9)",
            Standard2014: "the constant entry, 01 constant-name CONSTANT AS value (ISO §2014:13.10)"),
        new(ExtensionIds.IdDivision, "ID DIVISION for IDENTIFICATION DIVISION", ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu,
            "write IDENTIFICATION DIVISION (ISO §2023:11.2)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "write IDENTIFICATION DIVISION (§1985:VI.3.1)", Standard2002: "write IDENTIFICATION DIVISION (ISO §2002:11.1)",
            Standard2014: "write IDENTIFICATION DIVISION (ISO §2014:11.2)"),
        new(ExtensionIds.BritishSpelling, "ORGANISATION, INITIALISE, INITIALISED, SYNCHRONISED, FOREGROUND-COLOUR, BACKGROUND-COLOUR (British spellings)",
            ExtensionSupport.Accepted, "GnuCOBOL", "write ORGANIZATION, INITIALIZE, INITIALIZED, SYNCHRONIZED, FOREGROUND-COLOR, BACKGROUND-COLOR (ISO §2023:8.9)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "write ORGANIZATION, INITIALIZE, SYNCHRONIZED (§1985:IV.8)",
            Standard2002: "write ORGANIZATION, INITIALIZE, INITIALIZED, SYNCHRONIZED, FOREGROUND-COLOR, BACKGROUND-COLOR (ISO §2002:8.9)",
            Standard2014: "write ORGANIZATION, INITIALIZE, INITIALIZED, SYNCHRONIZED, FOREGROUND-COLOR, BACKGROUND-COLOR (ISO §2014:8.9)"),
        new(ExtensionIds.FunctionConcatenate, "FUNCTION CONCATENATE (the arguments one after another)", ExtensionSupport.Accepted, "GnuCOBOL",
            "FUNCTION CONCAT (ISO §2023:15.18)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; the STRING statement writes the values into an item (§1985:VI.6.25)",
            Standard2002: "none in COBOL-2002; the STRING statement writes the values into an item (ISO §2002:14.8.39)",
            Standard2014: "none in COBOL-2014; the STRING statement writes the values into an item (ISO §2014:14.9.39)"),
        new(ExtensionIds.FunctionHex, "FUNCTION HEX-OF, FUNCTION HEX-TO-CHAR (hexadecimal digits of characters, characters of hexadecimal digits)",
            ExtensionSupport.Accepted, "GnuCOBOL", "FUNCTION CONVERT with ANY ANUM HEX, and with HEX ANUM (ISO §2023:15.19)", Distinguishable: true, Spellings: [],
            ReservedWords: [], Standard1985: "none in COBOL-85; COBOL-2023 adds FUNCTION CONVERT", Standard2002: "none in COBOL-2002; COBOL-2023 adds FUNCTION CONVERT",
            Standard2014: "none in COBOL-2014; COBOL-2023 adds FUNCTION CONVERT"),
        new(ExtensionIds.FunctionModule,
            "FUNCTION MODULE-ID, MODULE-CALLER-ID, MODULE-SOURCE, MODULE-DATE, MODULE-TIME, MODULE-FORMATTED-DATE (facts of the running program)",
            ExtensionSupport.Accepted, "GnuCOBOL", "FUNCTION MODULE-NAME (ISO §2023:15.65) for the names; FUNCTION WHEN-COMPILED (ISO §2023:15.99) for the date and time",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none for the names in COBOL-85; FUNCTION WHEN-COMPILED (§1989:A.2.46) for the date and time",
            Standard2002: "none for the names in COBOL-2002; FUNCTION WHEN-COMPILED (ISO §2002:15.80) for the date and time",
            Standard2014: "none for the names in COBOL-2014; FUNCTION WHEN-COMPILED (ISO §2014:15.92) for the date and time"),
        new(ExtensionIds.FunctionStoredCharLength, "FUNCTION STORED-CHAR-LENGTH (the length without the trailing spaces)", ExtensionSupport.Accepted, "GnuCOBOL",
            "FUNCTION LENGTH (FUNCTION TRIM (argument TRAILING)) (ISO §2023:15.50, §2023:15.96)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2014 adds FUNCTION TRIM", Standard2002: "none in COBOL-2002; COBOL-2014 adds FUNCTION TRIM",
            Standard2014: "FUNCTION LENGTH (FUNCTION TRIM (argument TRAILING)) (ISO §2014:15.46, §2014:15.89)"),
        new(ExtensionIds.FunctionSubstituteCase, "FUNCTION SUBSTITUTE-CASE (SUBSTITUTE that takes a letter's two cases as one)", ExtensionSupport.Accepted, "GnuCOBOL",
            "FUNCTION SUBSTITUTE with ANYCASE before each pair (ISO §2023:15.87)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2023 adds FUNCTION SUBSTITUTE", Standard2002: "none in COBOL-2002; COBOL-2023 adds FUNCTION SUBSTITUTE",
            Standard2014: "none in COBOL-2014; COBOL-2023 adds FUNCTION SUBSTITUTE"),
        new(ExtensionIds.ListingControlLine, "a listing-control line (EJECT, SKIP1, SKIP2, SKIP3, TITLE literal)", ExtensionSupport.Accepted,
            MainframeAndMicroFocus, "the >>PAGE and >>LISTING directives (ISO §2023:7.3.19, §2023:7.3.18); no directive writes a title or blank rows",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "a comment line with a slant in the indicator area starts a page (§1985:IV.7.2.4); nothing writes a title or blank rows",
            Standard2002: "the >>PAGE and >>LISTING directives (ISO §2002:7.2.16, §2002:7.2.15); no directive writes a title or blank rows",
            Standard2014: "the >>PAGE and >>LISTING directives (ISO §2014:7.3.17, §2014:7.3.16); no directive writes a title or blank rows"),
        new(ExtensionIds.CompilerOptionLine, "a CBL or PROCESS line (compiler options before the IDENTIFICATION DIVISION)", ExtensionSupport.Accepted,
            "IBM Enterprise COBOL", "name the options on the compiler's command line; the options of a CBL or PROCESS line are IBM's and are ignored",
            Distinguishable: true, Spellings: [], ReservedWords: []),
        new(ExtensionIds.AssignDynamic, "ASSIGN TO DYNAMIC data-name (the item holds the file's name)", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "ASSIGN USING data-name (ISO §2023:12.4.5.3 GR3b)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2002 adds ASSIGN USING data-name (ISO §2002:12.3.4.3 GR3b)",
            Standard2002: "ASSIGN USING data-name (ISO §2002:12.3.4.3 GR3b)", Standard2014: "ASSIGN USING data-name (ISO §2014:12.4.4.3 GR3b)"),
        new(ExtensionIds.AssignExternal, "ASSIGN TO EXTERNAL name (the name is the file's external one)", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "leave the word EXTERNAL out: ASSIGN TO name", Distinguishable: true, Spellings: [], ReservedWords: []),
        new(ExtensionIds.AcceptOmitted, "ACCEPT OMITTED (waits for the Enter key)", ExtensionSupport.Accepted, "GnuCOBOL",
            "accept into a data item the program does not use otherwise", Distinguishable: true, Spellings: [], ReservedWords: []),
        new(ExtensionIds.SortReturn, "the special register SORT-RETURN", ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu,
            "the FILE STATUS items of the USING and GIVING files (ISO §2023:12.4.5.8), and a USE procedure (ISO §2023:14.9.49)",
            Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "the FILE STATUS items of the USING and GIVING files (§1985:VII.2.7), and a USE procedure (§1985:VII.4.6)",
            Standard2002: "the FILE STATUS items of the USING and GIVING files (ISO §2002:12.3.4.7), and a USE procedure (ISO §2002:14.8.45)",
            Standard2014: "the FILE STATUS items of the USING and GIVING files (ISO §2014:12.4.4.7), and a USE procedure (ISO §2014:14.9.45)"),
        new(ExtensionIds.PerformForever, "PERFORM FOREVER (a loop with no condition)", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "PERFORM UNTIL EXIT (ISO §2023:14.9.28.4 GR11)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "PERFORM UNTIL a condition that never becomes true (§1985:VI.6.21.2); COBOL-2023 adds PERFORM UNTIL EXIT",
            Standard2002: "PERFORM UNTIL a condition that never becomes true (ISO §2002:14.8.27.1); COBOL-2023 adds PERFORM UNTIL EXIT",
            Standard2014: "PERFORM UNTIL a condition that never becomes true (ISO §2014:14.9.27.1); COBOL-2023 adds PERFORM UNTIL EXIT"),
        new(ExtensionIds.CallStatic, "CALL STATIC literal (the program is linked and not loaded)", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "leave the word STATIC out: CALL literal", Distinguishable: true, Spellings: [], ReservedWords: []),
        new(ExtensionIds.CallGiving, "CALL ... GIVING identifier", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "CALL ... RETURNING identifier (ISO §2023:14.9.4.2)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2002 adds CALL ... RETURNING identifier (ISO §2002:14.8.4.1)",
            Standard2002: "CALL ... RETURNING identifier (ISO §2002:14.8.4.1)", Standard2014: "CALL ... RETURNING identifier (ISO §2014:14.9.4.1)"),
        new(ExtensionIds.CallReturningOmitted, "CALL ... RETURNING OMITTED or RETURNING NOTHING (the program gives no value)", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "leave the RETURNING phrase out", Distinguishable: true, Spellings: [], ReservedWords: []),
        new(ExtensionIds.InspectTrailing, "INSPECT ... TALLYING ... FOR TRAILING and INSPECT ... REPLACING TRAILING", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "INSPECT BACKWARD ... LEADING (ISO §2023:14.9.22.4 GR8)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none in COBOL-85; COBOL-2023 adds INSPECT BACKWARD ... LEADING", Standard2002: "none in COBOL-2002; COBOL-2023 adds INSPECT BACKWARD ... LEADING",
            Standard2014: "none in COBOL-2014; COBOL-2023 adds INSPECT BACKWARD ... LEADING"),
        new(ExtensionIds.RelationEquals, "EQUALS as a relational operator", ExtensionSupport.Accepted, MainframeAndMicroFocusAndGnu,
            "EQUAL TO (ISO §2023:8.8.4.2.2)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "EQUAL TO (§1985:VI.6.3.1.1)", Standard2002: "EQUAL TO (ISO §2002:8.8.4.1.1)", Standard2014: "EQUAL TO (ISO §2014:8.8.4.1.1)"),
        new(ExtensionIds.SetEnvironment, "SET ENVIRONMENT name TO value", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "none: the standard has no access to the environment (ISO §2023:14.9.39.2)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none: the standard has no access to the environment (§1985:VI.6.23.2)",
            Standard2002: "none: the standard has no access to the environment (ISO §2002:14.8.35.1)",
            Standard2014: "none: the standard has no access to the environment (ISO §2014:14.9.35.1)"),
        new(ExtensionIds.SetOptionLine, "a $SET line of compiler options in the source text", ExtensionSupport.Accepted, "Micro Focus",
            "SOURCE FORMAT for the reference format (ISO §2023:7.3.24); none for the other options", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "the option --source-format of the command line for the reference format; none for the other options",
            Standard2002: "SOURCE FORMAT for the reference format (ISO §2002:7.2.18); none for the other options",
            Standard2014: "SOURCE FORMAT for the reference format (ISO §2014:7.3.19); none for the other options"),
        new(ExtensionIds.PositionedDisplay, "DISPLAY of a literal or a data item at a screen position, with attributes", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "none: DISPLAY at a position shows a screen item of the SCREEN SECTION (ISO §2023:14.9.11.2)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none: the standard has no screens (§1985:VI.6.10.2)",
            Standard2002: "none: DISPLAY at a position shows a screen item of the SCREEN SECTION (ISO §2002:14.8.10.1)",
            Standard2014: "none: DISPLAY at a position shows a screen item of the SCREEN SECTION (ISO §2014:14.9.10.1)"),
        new(ExtensionIds.PositionedAccept, "ACCEPT of a data item at a screen position, with options", ExtensionSupport.Accepted, "Micro Focus and GnuCOBOL",
            "none: ACCEPT at a position reads a screen item of the SCREEN SECTION (ISO §2023:14.9.1.2)", Distinguishable: true, Spellings: [], ReservedWords: [],
            Standard1985: "none: the standard has no screens (§1985:VI.6.5.2)",
            Standard2002: "none: ACCEPT at a position reads a screen item of the SCREEN SECTION (ISO §2002:14.8.1.1)",
            Standard2014: "none: ACCEPT at a position reads a screen item of the SCREEN SECTION (ISO §2014:14.9.1.1)"),
        new(ExtensionIds.VendorStatementWords, "ENTRY, JSON GENERATE/PARSE, XML GENERATE/PARSE (words reserved, constructs refused)",
            ExtensionSupport.RefusedByName, MainframeAndMicroFocusAndGnu,
            "no standard construct: each statement is refused by name and no support is claimed",
            Distinguishable: true, Spellings: [], ReservedWords: ["END-JSON", "END-XML", "ENTRY", "JSON", "XML"]),
    ];

    private static Dictionary<string, NonstandardExtension>? _byId;
    private static Dictionary<string, NonstandardExtension>? _bySpelling;
    private static HashSet<string>? _reservedWords;

    /// <summary>The row with this id; an unknown id is a compiler defect (a use site naming a row that does not
    /// exist), never a user error.</summary>
    public static NonstandardExtension Get(string id) =>
        (_byId ??= Entries.ToDictionary(e => e.Id, StringComparer.Ordinal)) is var map && map.TryGetValue(id, out var row)
            ? row
            : throw new ArgumentException($"no nonstandard-extension row '{id}' (NonstandardExtensionRegister.Entries)", nameof(id));

    /// <summary>The usage spellings no reserved word stands for: a word of the program's own unless it is written where a usage is
    /// (<c>VendorWordRewriter</c>).</summary>
    public static IReadOnlyList<string> ContextualUsages { get; } =
        [.. Entries.Where(e => e.Support == ExtensionSupport.Accepted).SelectMany(e => e.Spellings.Except(e.ReservedWords))];

    /// <summary>The accepted usage row whose <see cref="NonstandardExtension.Spellings"/> include
    /// <paramref name="usageWord"/> (compared by the Annex C fold, <see cref="CobolNames.Comparer"/>), or null: the
    /// lookup the one usage funnel makes, so a new usage spelling is flagged by adding it to its row and nothing else.</summary>
    public static NonstandardExtension? ForUsageSpelling(string usageWord)
    {
        _bySpelling ??= Entries.Where(e => e.Support == ExtensionSupport.Accepted)
            .SelectMany(e => e.Spellings.Select(s => (s, e)))
            .ToDictionary(t => t.s, t => t.e, CobolNames.Comparer);
        return _bySpelling.GetValueOrDefault(usageWord);
    }

    /// <summary>Whether <paramref name="word"/> is a reserved word of this implementation on the account of ANY row: the
    /// §2023:4.2.10 GR3 additions (<see cref="NonstandardExtension.ReservedWords"/>, JSON, XML, COMP-3, ENTRY and the rest),
    /// which §2023:8.3.2.1 SR1 makes reserved words like the standard's own. It is compared as a keyword
    /// (<see cref="CobolKeywords.Comparer"/>, the basic-letter fold: a word written with an extended letter is no keyword).
    /// The one lookup the <c>&gt;&gt;COBOL-WORDS</c> category rules (§2023:7.3.10.3 SR3 and SR4) ask
    /// beside the three lists the standard prints, so a word added to a row reaches them with no edit.</summary>
    public static bool ReservesWord(string word) =>
        (_reservedWords ??= Entries.SelectMany(e => e.ReservedWords).ToHashSet(CobolKeywords.Comparer)).Contains(word);
}
