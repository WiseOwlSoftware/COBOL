// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.Json.Serialization;

namespace WiseOwl.Cobol.Listing;

/// <summary>
/// The source listing of one compilation: the source as read, with its COPY inclusions and programs. Lines are referred to by
/// their listing line number and files by their id. Every format (text, JSON) renders this one document.
/// </summary>
/// <remarks>The one listing model: built once by
/// the compiler's <c>ListingBuilder</c> from the source and the compiler's own data, and read by every renderer. Every type is
/// an immutable record. The summaries are the JSON schema's descriptions (<see cref="Json.ListingJsonSchema"/>), so they state
/// what a reader of the listing needs; notes for maintainers go in remarks.</remarks>
/// <param name="Header">The compiler, the edition, the compilation timestamp, the main source and the outcome.</param>
/// <param name="Files">Every file read: the source and each library text.</param>
/// <param name="Inclusions">Every COPY statement processed, in text order.</param>
/// <param name="Lines">The source section, in listing order: every physical line of every file read, each inclusion's lines
/// after the last line of its COPY statement.</param>
/// <param name="Programs">Every source unit, in text order, with its nesting and listing line range.</param>
/// <param name="Diagnostics">Every diagnostic the compilation reported of its source, in listing order: those placed on a line by
/// line and column, then those placed on none in the order they were reported.</param>
/// <param name="FlaggedConstructs">The diagnostics section's table of flagged constructs by edition:
/// one entry per construct an edition flag of <paramref name="Diagnostics"/> names (<see cref="ListingDiagnostic.Flag"/>), by
/// edition, kind and construct; empty when no diagnostic is an edition flag or the diagnostics section was not asked for.</param>
/// <param name="Displays">Every transfer of a DISPLAY directive to the listing, in the order the directives were processed.</param>
/// <param name="Options">The options section: every option of the compilation with its value and whether it is the default,
/// then the compiler and the host it ran on; empty when the section was not asked for.</param>
/// <param name="Statistics">The statistics section: lines by kind and by file, programs, statements, diagnostics by severity
/// and the verbs; null when the section was not asked for.</param>
/// <param name="DataMap">The data map and the file map: every name of the data division with what the compiler decided for it;
/// null when the section was not asked for or could not be produced.</param>
/// <param name="CrossReference">The cross-reference: every declared name with its definition and its references, and the PERFORM and
/// CALL graphs; null when the section was not asked for or could not be produced.</param>
/// <param name="ObjectCode">The COBOL to object-code map read from the assembly and its PDB, its instructions when the object-code
/// section was asked for; null when neither the object-code map nor the object code was asked for, or the compilation wrote no
/// assembly.</param>
/// <param name="Sections">Each section the listing was asked for, in the order of <see cref="ListingSection"/>: produced, or
/// why not. A section not asked for has no entry and its part of the document is empty: the
/// lines and the DISPLAY transfers are the source section's, the diagnostics the diagnostics section's. The header, the
/// files, the inclusions and the programs are always present, since the lines and every page heading refer to them.</param>
public sealed record ListingDocument(
    ListingHeader Header,
    IReadOnlyList<ListingFile> Files,
    IReadOnlyList<ListingInclusion> Inclusions,
    IReadOnlyList<ListingLine> Lines,
    IReadOnlyList<ListingProgram> Programs,
    IReadOnlyList<ListingDiagnostic> Diagnostics,
    IReadOnlyList<ListingFlaggedConstruct> FlaggedConstructs,
    IReadOnlyList<ListingDisplay> Displays,
    IReadOnlyList<ListingOption> Options,
    ListingStatistics? Statistics,
    ListingDataMap? DataMap,
    ListingCrossReference? CrossReference,
    ListingObjectCodeMap? ObjectCode,
    IReadOnlyList<ListingSectionStatus> Sections)
{
    /// <summary>The identifier of the JSON schema's major version 1: every JSON listing of this
    /// major carries it as <c>$schema</c>.</summary>
    public const string SchemaUrn = "urn:wiseowl:cobol:listing:v1";

    /// <summary>The schema version this compiler writes, <c>1.&lt;minor&gt;</c>: the minor grows when a property or an enum
    /// value is added, the major only when one is removed, renamed or changes meaning.</summary>
    public const string CurrentSchemaVersion = "1.1";

    /// <summary>The identifier of the schema the document follows: <c>urn:wiseowl:cobol:listing:v1</c> for every version of
    /// major 1.</summary>
    [JsonPropertyName("$schema"), JsonPropertyOrder(-2)]
    public string Schema { get; init; } = SchemaUrn;

    /// <summary>The schema version the document was written at, <c>&lt;major&gt;.&lt;minor&gt;</c>. A reader of major 1
    /// reads every 1.x document and ignores the properties it does not know.</summary>
    [JsonPropertyOrder(-1)]
    public string SchemaVersion { get; init; } = CurrentSchemaVersion;
}

/// <summary>How far the compilation got (the compiler's outcome, in the listing's own terms).</summary>
public enum ListingOutcome
{
    /// <summary>The assembly was written.</summary>
    Success,
    /// <summary>The text stages or the parser refused the source.</summary>
    FrontendError,
    /// <summary>The binder refused the program.</summary>
    BindError,
    /// <summary>The backend could not produce the assembly.</summary>
    BackendError,
    /// <summary>The source compiled, but the host refused to write the assembly.</summary>
    OutputNotWritable,
    /// <summary>The selected back end does not compile a construct the program uses, and refused it by name.</summary>
    BackendRefused,
}

/// <summary>The listing's identification.</summary>
/// <param name="CompilerVersion">The compiler's informational version.</param>
/// <param name="Edition">The edition's year as <c>--std</c> spells it (85, 2002, 2014, 2023).</param>
/// <param name="EditionName">The edition's name.</param>
/// <param name="CompiledAt">The compilation's one instant: the same instant WHEN-COMPILED and
/// DATE-COMPILED's replacement denote.</param>
/// <param name="MainSource">The path of the source file compiled.</param>
/// <param name="Outcome">How far the compilation got.</param>
/// <param name="Parse">Whether the source was parsed, and whether the parse had to recover from a syntax error: the program
/// map and the statistics' programs, statements and verbs are read off the parse, so after a recovery they hold only what the
/// recovery kept.</param>
/// <param name="Backend">The back end that produced (or refused) the assembly, by the name <c>--backend</c> spells; null when the compilation stopped before a back end ran.</param>
public sealed record ListingHeader(string CompilerVersion, int Edition, string EditionName, DateTimeOffset CompiledAt,
    string MainSource, ListingOutcome Outcome, ListingParse Parse, string? Backend);

/// <summary>What the parse made of the source.</summary>
public enum ListingParse
{
    /// <summary>The source was not parsed: the text stages refused it.</summary>
    NotParsed,
    /// <summary>The parse read the whole source with no syntax error.</summary>
    Parsed,
    /// <summary>The parse recovered from a syntax error and may have skipped source: a program, statement or verb the
    /// recovery skipped is missing from the program map and the statistics.</summary>
    Recovered,
}

/// <summary>Whether a file is the compilation's source or a library text a COPY statement read.</summary>
public enum ListingFileRole
{
    /// <summary>The source file the compilation was asked to compile.</summary>
    Source,
    /// <summary>A library text a COPY statement read.</summary>
    Library,
}

/// <summary>One file the compilation read.</summary>
/// <param name="Id">1-based; the source is 1.</param>
/// <param name="Path">The path as the compilation read it.</param>
/// <param name="Role">Source or library text.</param>
/// <param name="Sha256">The lowercase hexadecimal SHA-256 digest of the file's bytes as read.</param>
public sealed record ListingFile(int Id, string Path, ListingFileRole Role, string Sha256);

/// <summary>What became of a COPY statement.</summary>
public enum ListingInclusionOutcome
{
    /// <summary>The library text was found and copied.</summary>
    Found,
    /// <summary>No library text of that name was found; nothing was copied.</summary>
    NotFound,
    /// <summary>The library text copies itself, directly or through others; it was not copied again.</summary>
    Circular,
}

/// <summary>One COPY statement and the library text it brought in.</summary>
/// <param name="Id">1-based, in text order.</param>
/// <param name="Parent">The inclusion whose library text holds the COPY statement, or null for the source.</param>
/// <param name="Depth">1 for a COPY statement of the source, one more per library text it is nested in.</param>
/// <param name="CopyLine">The listing line the COPY word stands on.</param>
/// <param name="CopyLastLine">The listing line the statement ends on; the inclusion's lines follow it.</param>
/// <param name="TextName">The text-name or literal the statement names.</param>
/// <param name="LibraryName">The library-name or literal of its OF / IN phrase, or null.</param>
/// <param name="File">The <see cref="ListingFile.Id"/> of the library text read, or null when none was.</param>
/// <param name="Outcome">Found, not found or circular.</param>
/// <param name="Suppress">The statement writes the SUPPRESS phrase: the library text it incorporates is not listed, and the
/// statement itself is (§2023:7.2.3.4 GR4).</param>
public sealed record ListingInclusion(int Id, int? Parent, int Depth, int CopyLine, int CopyLastLine, string TextName,
    string? LibraryName, int? File, ListingInclusionOutcome Outcome, bool Suppress);

/// <summary>The reference format a physical line was read in.</summary>
public enum ListingLineForm
{
    /// <summary>Fixed-form reference format: sequence area, indicator area, areas A and B, identification area.</summary>
    Fixed,
    /// <summary>Free-form reference format.</summary>
    Free,
}

/// <summary>What a physical line is: the front end's <c>PhysicalLineKind</c>, with a comment-entry candidate settled by the
/// parse. The compiler maps one to the other in one switch a drift test holds total.</summary>
public enum ListingLineKind
{
    /// <summary>A line of program text.</summary>
    Source,
    /// <summary>A comment line: the fixed-form <c>*</c> indicator, or the floating comment indicator.</summary>
    Comment,
    /// <summary>A comment line with the fixed-form slant (<c>/</c>) indicator, which ejects a page before it is listed.</summary>
    PageEjectComment,
    /// <summary>A debugging line: the fixed-form <c>D</c> indicator, or the floating <c>&gt;&gt;D</c> indicator.</summary>
    DebuggingLine,
    /// <summary>A fixed-form continuation line (the hyphen indicator).</summary>
    Continuation,
    /// <summary>A compiler directive line, where the edition has compiler directives.</summary>
    Directive,
    /// <summary>A line of the comment-entry of an IDENTIFICATION DIVISION paragraph such as AUTHOR or DATE-COMPILED.</summary>
    CommentEntry,
    /// <summary>A line the NIST CCVS column-7 conventions exclude (the <c>--nist</c> dialect only).</summary>
    CcvsExcluded,
    /// <summary>A line whose indicator area holds a character that is no indicator, read as program text.</summary>
    NotAnIndicator,
    /// <summary>A blank line: nothing but spaces in its program text.</summary>
    Blank,
    /// <summary>A CBL or PROCESS line: the compiler options of IBM Enterprise COBOL, which this compiler ignores.</summary>
    CompilerOptions,
    /// <summary>A line that controls the listing (EJECT, SKIP1, SKIP2, SKIP3 or TITLE), which the source section does not print.</summary>
    ListingControl,
}

/// <summary>Which replacement, if any, the compiler made of a line's text (<see cref="ListingLine.Replaced"/>).</summary>
public enum ListingReplacement
{
    /// <summary>The line was compiled as written.</summary>
    None,
    /// <summary>The first line of a DATE-COMPILED paragraph, whose paragraph "is replaced during compilation with a paragraph
    /// of the form" <c>DATE-COMPILED. current date.</c> (§1985:VI.3.4.4 GR1): the listing prints the replacement in its place.</summary>
    DateCompiled,
    /// <summary>A further line of the comment-entry of a replaced DATE-COMPILED paragraph: replaced with the paragraph, so
    /// the text listing does not print it (the model keeps the written text).</summary>
    DateCompiledEntry,
    /// <summary>A replacing action of a REPLACE statement or of a COPY statement's REPLACING phrase matched text that begins
    /// on the line, so what was compiled is not what was written: the text listing prints the line as written, marked 'R',
    /// and under it the compiled text.</summary>
    Replacing,
}

/// <summary>Whether the source section prints a LINE, the one answer:
/// <see cref="ListingLine.Printing"/>. The text renderer prints a <see cref="Printed"/> line, the HTML renderer collapses every
/// other one, and the statistics count every other one as not listed.</summary>
public enum ListingLinePrinting
{
    /// <summary>The source section prints the line.</summary>
    Printed,
    /// <summary>The LISTING state, or a COPY ... SUPPRESS statement, keeps the line out (<see cref="ListingLine.Listed"/> false).</summary>
    NotListed,
    /// <summary>A further line of the comment-entry of a replaced DATE-COMPILED paragraph
    /// (<see cref="ListingReplacement.DateCompiledEntry"/>): the paragraph's replacement stands in its place.</summary>
    ReplacedWithDateCompiled,
    /// <summary>The line controls the listing (<see cref="ListingLineKind.ListingControl"/>): what it asked for stands on the line after it.</summary>
    ActedOn,
}

/// <summary>One physical line of the source section.</summary>
/// <param name="Number">The listing line number, 1-based, unique in the document.</param>
/// <param name="File">The <see cref="ListingFile.Id"/> the line is read from.</param>
/// <param name="FileLine">The 1-based physical line of that file.</param>
/// <param name="Inclusion">The <see cref="ListingInclusion.Id"/> the line belongs to; null for the source.</param>
/// <param name="Depth">The inclusion depth, 0 for the source.</param>
/// <param name="Form">Fixed or free form.</param>
/// <param name="Kind">What the line is.</param>
/// <param name="Text">The physical text as the file holds it, tabs expanded.</param>
/// <param name="Omitted">A false conditional-compilation branch omitted the line.</param>
/// <param name="Listed">The visibility pass's answer: the LISTING state, a LISTING directive line or a COPY ... SUPPRESS statement
/// lists the line. The source section prints a listed line unless it is a further comment-entry line of a replaced
/// DATE-COMPILED paragraph (<paramref name="Replacement"/> is <see cref="ListingReplacement.DateCompiledEntry"/>).</param>
/// <param name="PageBreakBefore">The visibility pass's answer: a page starts before it.</param>
/// <param name="Program">The <see cref="ListingProgram.Id"/> of the innermost program containing the line.</param>
/// <param name="Replacement">Which replacement the compiler made of the line, if any.</param>
/// <param name="Replaced">What the compiler compiled in place of <paramref name="Text"/>: DATE-COMPILED's replacement, printed in
/// its place; or, for a line a replacing action changed, the resultant text compiled from it (one line of text per resultant
/// line, joined by line feeds; empty when the replacement removed everything the line held), printed under it.</param>
/// <param name="Diagnostics">The <see cref="ListingDiagnostic.Id"/> of each diagnostic placed on the line, in listing order.</param>
/// <param name="Margin">What the text listing prints in the line's margin: on a line that declares a data item, what the data map says
/// of it (its offset, length and usage); on a line that writes references, the listing lines that define the names it uses (the
/// cross-reference); null when the line has neither or the section that says it was not asked for.</param>
/// <param name="Names">Each reference written on the line, in column order (the cross-reference's references placed on it, its
/// definitions aside): the HTML listing links each to its definition; empty when the cross-reference was not asked for.</param>
/// <param name="Spans">What the compiler read each stretch of <paramref name="Text"/> as, in column order and never overlapping: its
/// reference-format areas, comments, words, literals, picture character-strings and separators, at the edition in force. The HTML
/// listing colours the text by them; text no span covers (spaces, a line no stage read) has no class.</param>
public sealed record ListingLine(int Number, int File, int FileLine, int? Inclusion, int Depth, ListingLineForm Form,
    ListingLineKind Kind, string Text, bool Omitted, bool Listed, bool PageBreakBefore, int? Program,
    ListingReplacement Replacement, string? Replaced, IReadOnlyList<int> Diagnostics, ListingMargin? Margin,
    IReadOnlyList<ListingNameUse> Names, IReadOnlyList<ListingSpan> Spans)
{
    /// <summary>The one answer to whether the source section prints the line,
    /// read from the facts the builder recorded: <see cref="Listed"/>, then <see cref="Kind"/> and <see cref="Replacement"/>. It is derived, not
    /// written to the JSON listing, so a reader of a JSON listing gets the same answer from the same facts.</summary>
    [JsonIgnore]
    public ListingLinePrinting Printing =>
        !Listed ? ListingLinePrinting.NotListed
        : Kind == ListingLineKind.ListingControl ? ListingLinePrinting.ActedOn
        : Replacement == ListingReplacement.DateCompiledEntry ? ListingLinePrinting.ReplacedWithDateCompiled
        : ListingLinePrinting.Printed;

    /// <summary>The blank rows a SKIP1, SKIP2 or SKIP3 line asked for before this line; absent when none did.</summary>
    public int? SpaceBefore { get; init; }

    /// <summary>The title a TITLE line gave the pages of the source section from this line on; absent on every other line.</summary>
    public string? Title { get; init; }
}

/// <summary>One classified stretch of a listing line's text.</summary>
/// <param name="Column">The 1-based character position in the line's text (<see cref="ListingLine.Text"/>, tabs expanded) of its
/// first character.</param>
/// <param name="Length">How many characters it covers.</param>
/// <param name="Class">What the compiler read the stretch as.</param>
public readonly record struct ListingSpan(int Column, int Length, ListingSpanClass Class);

/// <summary>What the compiler read a stretch of source text as: the reference-format areas and the
/// kinds of line as the reference format decided them, and each word, literal and separator as the lexer and the parse read it at
/// the edition in force. The front end's <c>SourceTextClass</c>, mapped in one switch a drift test holds total.</summary>
public enum ListingSpanClass
{
    /// <summary>The sequence number area of a fixed-form line, positions 1 to 6.</summary>
    SequenceArea,
    /// <summary>The indicator area of a fixed-form line, position 7, when it holds an indicator.</summary>
    Indicator,
    /// <summary>The text of a fixed-form line past margin R, which the compiler ignores (the identification area).</summary>
    IdentificationArea,
    /// <summary>A comment: the text of a comment line, an inline comment, or a debugging line read as a comment.</summary>
    Comment,
    /// <summary>A comment-entry of an identification division paragraph.</summary>
    CommentEntry,
    /// <summary>A compiler directive line.</summary>
    Directive,
    /// <summary>A reserved word of the edition in force.</summary>
    ReservedWord,
    /// <summary>A word read as a keyword that the edition in force does not reserve: a context-sensitive word in its context, a word
    /// a general format recognizes by its spelling, or a later edition's keyword.</summary>
    ContextWord,
    /// <summary>An intrinsic-function-name or the function-name a FUNCTION reference names.</summary>
    FunctionName,
    /// <summary>A user-defined word or a system-name: a word read as a name.</summary>
    UserWord,
    /// <summary>A level-number.</summary>
    LevelNumber,
    /// <summary>An alphanumeric literal, hexadecimal ones included.</summary>
    AlphanumericLiteral,
    /// <summary>A national literal.</summary>
    NationalLiteral,
    /// <summary>A boolean literal.</summary>
    BooleanLiteral,
    /// <summary>A numeric literal.</summary>
    NumericLiteral,
    /// <summary>A figurative constant, and the ALL that prefixes one.</summary>
    FigurativeConstant,
    /// <summary>A picture character-string.</summary>
    Picture,
    /// <summary>A separator other than the space: the period, comma, semicolon, parentheses, colon and pseudo-text delimiter.</summary>
    Separator,
    /// <summary>An arithmetic, relational, concatenation or invocation operator.</summary>
    Operator,
    /// <summary>The text of an embedded precompiler block (EXEC ... END-EXEC).</summary>
    EmbeddedText,
    /// <summary>A character-string of the pseudo-text, or of another operand of the REPLACING phrase, of a COPY or REPLACE statement:
    /// text the compiler compares or puts in place of other text.</summary>
    PseudoText,
    /// <summary>A character no lexical rule reads, which the compiler reports.</summary>
    Unrecognized,
}

/// <summary>The kind of source unit a <see cref="ListingProgram"/> is.</summary>
public enum ListingProgramKind
{
    /// <summary>A program.</summary>
    Program,
    /// <summary>A user-defined function.</summary>
    Function,
    /// <summary>A class definition.</summary>
    Class,
    /// <summary>An interface definition.</summary>
    Interface,
    /// <summary>The factory definition of a class.</summary>
    Factory,
    /// <summary>The object (instance) definition of a class.</summary>
    Object,
    /// <summary>A method definition.</summary>
    Method,
}

/// <summary>One source unit of the compilation group.</summary>
/// <param name="Id">0-based, in text order.</param>
/// <param name="Name">The name its identification paragraph declares, as written.</param>
/// <param name="Kind">Program, function, class, ...</param>
/// <param name="Parent">The <see cref="Id"/> of the unit that directly contains it, or null.</param>
/// <param name="Depth">0 for an outermost unit.</param>
/// <param name="FirstLine">The first listing line of the unit.</param>
/// <param name="LastLine">The last listing line of the unit.</param>
/// <param name="Attributes">What the compiler decided for a program or function it bound (its COMMON, INITIAL, RECURSIVE and
/// PROTOTYPE attributes, its externalized name and its .NET type), from the symbol table: null when the bind did not finish, when
/// neither the program map nor the data map was asked for, and for a class, interface, factory, object or method.</param>
public sealed record ListingProgram(int Id, string Name, ListingProgramKind Kind, int? Parent, int Depth, int FirstLine, int LastLine,
    ListingProgramAttributes? Attributes);

/// <summary>The sections of a listing (<c>--listing-sections</c>). A section joins this enum
/// with its builder, so a request can name only a section the compiler can produce.</summary>
public enum ListingSection
{
    /// <summary>The source section: every physical line of every file read, with the DISPLAY directive's transfers.</summary>
    Source,
    /// <summary>The program map: every source unit, its nesting and its listing lines.</summary>
    Programs,
    /// <summary>The diagnostics: each at its line in the source section, and all of them in the summary at the end.</summary>
    Diagnostics,
    /// <summary>The options in effect: every option with its value and whether it is the default, the compiler and the host.</summary>
    Options,
    /// <summary>The statistics: lines by kind and by file, programs, statements, diagnostics by severity, and each verb with
    /// its count and its lines.</summary>
    Statistics,
    /// <summary>The data map and the file map: every data item, condition-name, index-name, constant-name, report-name, cd-name
    /// and file-name with its level, offset, lengths, usage, picture and the .NET field it became, and each file's keys, reports
    /// and connector; and, in the source section, each data description line's offset, length and usage in the margin.</summary>
    DataMap,
    /// <summary>The cross-reference: every declared name with its definition and each reference the program wrote to it, classified
    /// read, written or modified, the PERFORM and CALL graphs; and, in the source section, each line's names and a statement line's
    /// definitions in the margin.</summary>
    CrossReference,
    /// <summary>The object-code map: each COBOL statement's method and IL offset range, read from the assembly the compilation wrote
    /// and its portable PDB.</summary>
    ObjectMap,
    /// <summary>The object code: under each COBOL statement, its IL instructions, decoded from the assembly the compilation wrote.</summary>
    ObjectCode,
}

/// <summary>How serious a diagnostic is.</summary>
public enum ListingSeverity
{
    /// <summary>An error: the compilation fails.</summary>
    Error,
    /// <summary>A warning: the compilation does not fail.</summary>
    Warning,
    /// <summary>Information.</summary>
    Info,
}

/// <summary>One diagnostic of the compilation, placed on the listing line it names.</summary>
/// <param name="Id">1-based, in listing order.</param>
/// <param name="Code">The diagnostic's code (<c>COBOL0001</c>).</param>
/// <param name="Severity">Error, warning or information.</param>
/// <param name="Message">The diagnostic's text, which names the rule of the edition in force where it cites one.</param>
/// <param name="Line">The listing line the diagnostic is placed on, or null when it names no place in a file the listing lists
/// (a diagnostic about the compilation as a whole, or about text the compiler generated).</param>
/// <param name="File">The <see cref="ListingFile.Id"/> of the file it names, or null when <paramref name="Line"/> is.</param>
/// <param name="FileLine">The 1-based physical line of that file, or null when <paramref name="Line"/> is.</param>
/// <param name="Column">The 1-based character position in that line's text (<see cref="ListingLine.Text"/>, tabs expanded),
/// or null when <paramref name="Line"/> is.</param>
/// <param name="Citations">Each citation of the standard the message makes, in the order written.</param>
/// <param name="Flag">The edition flag the diagnostic is (an obsolete or removed construct, a nonstandard extension in use), as the
/// compiler raised it; null for any other diagnostic.</param>
public sealed record ListingDiagnostic(int Id, string Code, ListingSeverity Severity, string Message, int? Line, int? File,
    int? FileLine, int? Column, IReadOnlyList<ListingCitation> Citations, ListingFlag? Flag);

/// <summary>What an edition flag says of the construct it names.</summary>
public enum ListingFlagKind
{
    /// <summary>The construct is archaic in the edition compiled to: still conforming, flagged by a warning (COBOL0903), with no
    /// schedule for its removal.</summary>
    Archaic,
    /// <summary>The construct is obsolete in the edition compiled to: still conforming, flagged by a warning (COBOL0903).</summary>
    Obsolete,
    /// <summary>The edition compiled to removed the construct: an error, or under <c>--permissive</c> a warning that keeps the
    /// meaning the construct had before (COBOL0902, or the code its construct pins).</summary>
    Removed,
    /// <summary>The construct is a nonstandard extension the compiler accepts, flagged under <c>--flag-extensions</c>, and an error
    /// under <c>--strict</c> (COBOL2894).</summary>
    Extension,
    /// <summary>The program breaks a rule of the edition compiled to that the compiler need not enforce: a warning that says what the program does, or an
    /// error (section 3.14 of the conformance statement).</summary>
    Relaxed,
}

/// <summary>An edition flag: what a diagnostic says of the construct it names, as the compiler raised it.
/// </summary>
/// <param name="Kind">Archaic, obsolete, removed, extension or relaxed.</param>
/// <param name="Construct">The identifier of the construct in the compiler's register of constructs, of nonstandard
/// extensions or of relaxed rules (<c>exit-program-archaic-2023</c>, <c>usage-comp-3</c>, <c>empty-perform</c>).</param>
/// <param name="Description">The construct as a user would name it.</param>
/// <param name="Edition">The edition, as <c>--std</c> spells its year (85, 2002, 2014, 2023), that made the construct obsolete or
/// removed it; for an extension and a relaxed rule, the edition compiled to, whose standard does not define it or has the rule.</param>
public sealed record ListingFlag(ListingFlagKind Kind, string Construct, string Description, int Edition);

/// <summary>One row of the table of flagged constructs by edition: a construct, the edition and
/// kind of its flag, and every diagnostic that flags it.</summary>
/// <param name="Edition">The edition of the flag (<see cref="ListingFlag.Edition"/>).</param>
/// <param name="Kind">Archaic, obsolete, removed, extension or relaxed.</param>
/// <param name="Construct">The construct's identifier (<see cref="ListingFlag.Construct"/>).</param>
/// <param name="Description">The construct as a user would name it.</param>
/// <param name="Diagnostics">The <see cref="ListingDiagnostic.Id"/> of each diagnostic that flags the construct, in listing order;
/// their number is the construct's count.</param>
public sealed record ListingFlaggedConstruct(int Edition, ListingFlagKind Kind, string Construct, string Description,
    IReadOnlyList<int> Diagnostics);

/// <summary>One transfer of a DISPLAY directive to the listing (§2023:7.3.12.4 GR1, GR5 a), GR6
/// ): printed at its directive's place whether or not a LISTING directive suppresses that line (GR2).</summary>
/// <param name="Line">The listing line of the DISPLAY directive.</param>
/// <param name="Text">The data transferred: each operand's image, in the order written, separated by one space.</param>
public sealed record ListingDisplay(int Line, string Text);

/// <summary>Whether a section was produced and, when not, why: a section is never left out
/// silently.</summary>
/// <param name="Section">The section.</param>
/// <param name="Produced">Whether the listing holds the section.</param>
/// <param name="Reason">Why the section was not produced (the phase that stopped it), or null when it was.</param>
public sealed record ListingSectionStatus(ListingSection Section, bool Produced, string? Reason);
