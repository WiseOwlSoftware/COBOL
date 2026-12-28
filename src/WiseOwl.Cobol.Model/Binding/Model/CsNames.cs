// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Globalization;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Control.Signals;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Runtime.Verbs;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The one allocator of the CLR names a module emits for a COBOL word.
/// The names are decided here, at
/// bind time, and are the module's ABI: a program compiled by either backend (Roslyn, or a direct-CIL one) exposes the
/// same type, field and method names, so one can call or inherit from the other. Uniqueness bites on a REFERENCE, not on
/// a declaration (ISO §2023:8.4.2.1: "In order to use a resource, a statement shall contain a reference that uniquely
/// identifies that resource"), so two subordinates of one group may share a data-name; and a data-name may legally be
/// spelled like a member the emitter itself writes into the same type, a subordinate named <c>AsImage</c> or
/// <c>Equals</c>, a record named <c>CloseFiles</c>. So every such name is allocated in a <see cref="CsNameScope"/> that
/// is seeded with the scope's reserved names: the base name if it is free, else the smallest free <c>_2</c>, <c>_3</c>,
/// … in source order. The COBOL word itself is untouched (<see cref="DataItem.CobolName"/>).
/// <para>A new member the emitter writes into a record struct or a program class is added to its set here, in the
/// same change, <c>CsNameReservationDriftTests</c> reads every member declaration the code generator writes and is
/// red when one is spelled like a COBOL word and is in neither set.</para>
/// <para>every scope is also seeded with <see cref="ImportedTypeNames"/>: the generated file imports
/// <c>System</c> and the runtime's namespaces and names their types by simple name (<c>CobolString.Store(…)</c>,
/// <c>HostLanding.LandText(…)</c>, <c>Int128</c>), and a member, field or parameter spelled like one of them shadows the
/// type for every such reference in its scope, which would make the C# compiler reject legal COBOL.</para>
/// <para>Every scope is likewise seeded with <see cref="CSharpReservedKeywords"/>: a lowercase data-name such as <c>int</c> or
/// <c>double</c> is a legal COBOL word and a legal CLR name, but not a C# identifier. A name allocated here is therefore
/// never a C# keyword, so it is the same text in the CLR metadata and in the generated C#, and it stays a valid
/// identifier when a prefix or suffix is joined to it (<c>_redef_int_2</c>, <c>_scell_int_2</c>). An <c>@int</c> escape
/// would be a C#-only spelling stored on the model, and a name derived from it (<c>_redef_@int</c>) would be
/// refused by the C# compiler. A CIL backend loses nothing: <c>int_2</c> is an ordinary CLR name.</para>
/// </summary>
public static class CsNames
{
    /// <summary>The members a group's <c>record struct</c> carries that are not its COBOL members: the image and
    /// leaf-vector facilities the emitter writes (<c>RecordStructEmitter</c>, <c>GroupImageCodec</c>) and the members
    /// C# synthesizes for every <c>record struct</c> (a field spelled like one is CS0102).</summary>
    public static readonly FrozenSet<string> RecordStructMembers = FrozenSet.ToFrozenSet(
    [
        // written by the emitter (RecordStructEmitter.EmitLeafMethods; GroupImageCodec)
        "AsImage", "FromImage", "AsBits", "FromBits", "AsNat", "FromNat", "CurrentImage", "AsVarImage", "FromVarImage",
        "CurrentExtents", "FromContiguousImage", "AsLeaves", "WithLeaves",
        // synthesized by C# for a record struct (and the operators' metadata names)
        "Equals", "GetHashCode", "ToString", "PrintMembers", "Deconstruct", "EqualityContract",
        "op_Equality", "op_Inequality",
    ], StringComparer.Ordinal);

    /// <summary>The members a program class carries that are not its records: the <c>ICobolProgram</c> surface the
    /// emitter implements (<c>ProgramClassEmitter</c>; <c>WiseOwl.Cobol.Runtime.Control.ICobolProgram</c> and its base <c>INonfatalSelector</c>).</summary>
    public static readonly FrozenSet<string> ProgramClassMembers = FrozenSet.ToFrozenSet(
        ["Call", "CloseFiles", "EndStorage", "Activate", "DescribeExternals", "Edition", "NonfatalDispatch"], StringComparer.Ordinal);

    /// <summary>The members a generated host-entry class carries (<c>HostEntryEmitter</c>):
    /// <c>Call</c>, the .NET counterpart of a CALL statement, and <c>Cancel</c>, of a CANCEL statement. Its
    /// published record structs AND the <c>Call</c> parameters are allocated in the same scope (the <c>Call</c> body
    /// names each record type by its simple name, which a parameter of that spelling would shadow) so a description
    /// whose word spells any of them is given the next free name.</summary>
    public static readonly FrozenSet<string> HostEntryMembers = FrozenSet.ToFrozenSet(["Call", "Cancel"], StringComparer.Ordinal);

    /// <summary>The base library's namespace the generated file imports (<see cref="ImportedNamespaces"/>).</summary>
    public const string SystemNamespace = nameof(System);
    /// <summary>The runtime namespaces every generated file imports, whatever the program uses: the value library, the functions, the statement
    /// runtime and the run unit with its inter-program ABI (<see cref="ImportedNamespaces"/>). The C# printer names a type of these by its simple
    /// name and a type of any other runtime namespace in full. Each is stated by a type it holds.</summary>
    public static readonly IReadOnlyList<string> CoreRuntimeNamespaces =
    [
        typeof(ICobolProgram).Namespace!, typeof(StopRun).Namespace!, typeof(NumericFunctions).Namespace!,
        typeof(CobolVarGroup).Namespace!, typeof(CobolNum).Namespace!, typeof(CobolTable).Namespace!, typeof(CobolString).Namespace!,
        typeof(CobolInspect).Namespace!, typeof(MessageTag).Namespace!,
    ];
    /// <summary>The file-I/O facade's namespace (<see cref="ImportedNamespaces"/>).</summary>
    public static readonly string RuntimeIoNamespace = typeof(WiseOwl.Cobol.Runtime.IO.CobolFile).Namespace!;
    /// <summary>The EC signal type's namespace (<see cref="ImportedNamespaces"/>).</summary>
    public static readonly string RuntimeExceptionsNamespace = typeof(WiseOwl.Cobol.Runtime.Exceptions.CobolFatalException).Namespace!;
    /// <summary>The OBJECT-COMPUTER CHARACTER CLASSIFICATION types' namespace (<see cref="ImportedNamespaces"/>).</summary>
    public static readonly string RuntimeGlobalizationNamespace = typeof(WiseOwl.Cobol.Runtime.Globalization.CharacterClassification).Namespace!;

    /// <summary>The namespaces a program module imports (<c>ProgramEmitter.Emit</c> states each as a <c>ModuleDecl.Imports</c> entry, which the C# printer writes as
    /// <c>using global::&lt;namespace&gt;;</c> inside the module's namespace), so the types of each are named by simple name in the emitted C#. The one list
    /// <see cref="ImportedTypeNames"/> is derived from; the emitter names each by its member above, so it cannot import one that is not here.</summary>
    public static readonly IReadOnlyList<string> ImportedNamespaces =
        [SystemNamespace, .. CoreRuntimeNamespaces, RuntimeIoNamespace, RuntimeExceptionsNamespace, RuntimeGlobalizationNamespace];

    /// <summary>The simple name of every type the generated file's using directives import
    /// (<see cref="ImportedNamespaces"/>): the public, non-nested types of those namespaces in the runtime assembly and,
    /// for <c>System</c>, in the core library the generated code is compiled against. Derived by reflection, never listed
    /// by hand, so a type added to the runtime is reserved by the build that adds it. A COBOL word spelled like one is
    /// given the next free name by <see cref="Allocate"/> in every <see cref="CsNameScope"/>: the type it would shadow
    /// is named by simple name in the scope's code. Case-sensitive, as C# is: <c>HostLanding</c> is reserved,
    /// <c>HOSTLANDING</c> is a different identifier.</summary>
    public static readonly FrozenSet<string> ImportedTypeNames = DeriveImportedTypeNames();

    /// <summary>The C# reserved keywords (<c>int</c>, <c>double</c>, <c>void</c>, …). Every <see cref="CsNameScope"/>
    /// holds them, so <see cref="Allocate"/> never returns one and a CLR name needs no C#-only <c>@</c> spelling. The contextual keywords (<c>var</c>, <c>value</c>, <c>record</c>) are identifiers wherever a declaration
    /// puts a name, so they are not here. Written here rather than read from Roslyn, because the model references no
    /// code-generation backend: <c>CsNameReservationDriftTests</c> is red the day the set differs from the
    /// reserved keywords of the Roslyn the compiler builds against (<c>SyntaxFacts.GetReservedKeywordKinds</c>), so a
    /// Roslyn upgrade that reserves a keyword is caught by the build that takes it.</summary>
    public static readonly FrozenSet<string> CSharpReservedKeywords = FrozenSet.ToFrozenSet(
    [
        "__arglist", "__makeref", "__reftype", "__refvalue",
        "abstract", "as", "base", "bool", "break", "byte", "case", "catch", "char", "checked", "class", "const",
        "continue", "decimal", "default", "delegate", "do", "double", "else", "enum", "event", "explicit", "extern",
        "false", "finally", "fixed", "float", "for", "foreach", "goto", "if", "implicit", "in", "int", "interface",
        "internal", "is", "lock", "long", "namespace", "new", "null", "object", "operator", "out", "override", "params",
        "private", "protected", "public", "readonly", "ref", "return", "sbyte", "sealed", "short", "sizeof",
        "stackalloc", "static", "string", "struct", "switch", "this", "throw", "true", "try", "typeof", "uint", "ulong",
        "unchecked", "unsafe", "ushort", "using", "virtual", "void", "volatile", "while",
    ], StringComparer.Ordinal);

    /// <summary>Whether <paramref name="c"/> may begin a CLR name the module emits: a letter (Unicode categories Lu, Ll,
    /// Lt, Lm, Lo), a letter number (Nl) or the underscore. This is the C# rule, so a name built from these characters is
    /// the same text in either backend's output and the Roslyn backend writes it unescaped. The CLS (ECMA-335 Partition I,
    /// CLS Rule 4, after Unicode Technical Report 15 Annex 7) admits the same start characters without the underscore, which it
    /// lets only continue a name: a name that begins with one is not CLS-compliant, and the emitted assemblies make no claim of
    /// CLS compliance (they carry no <c>CLSCompliantAttribute</c>). Stated here, never
    /// asked of Roslyn, because the model references no code-generation backend;
    /// <c>RoslynFreeSeamDriftTests</c> pins it to <c>SyntaxFacts.IsIdentifierStartCharacter</c> for every UTF-16 code
    /// unit.</summary>
    public static bool IsIdentifierStartCharacter(char c) =>
        c < 0x80 ? char.IsAsciiLetter(c) || c == '_' : IsLetter(CharUnicodeInfo.GetUnicodeCategory(c));

    /// <summary>Whether <paramref name="c"/> may continue a CLR name the module emits: a character that may begin one
    /// (<see cref="IsIdentifierStartCharacter"/>), a decimal digit (Nd), a connector punctuation (Pc), a combining mark
    /// (Mn, Mc) or a formatting character (Cf); the C# rule, and the CLS's for a character after the first, pinned to
    /// <c>SyntaxFacts.IsIdentifierPartCharacter</c> by <c>RoslynFreeSeamDriftTests</c>.</summary>
    public static bool IsIdentifierPartCharacter(char c) =>
        c < 0x80
            ? char.IsAsciiLetterOrDigit(c) || c == '_'
            : CharUnicodeInfo.GetUnicodeCategory(c) is var cat
                && (IsLetter(cat) || cat is UnicodeCategory.DecimalDigitNumber or UnicodeCategory.ConnectorPunctuation
                    or UnicodeCategory.NonSpacingMark or UnicodeCategory.SpacingCombiningMark or UnicodeCategory.Format);

    private static bool IsLetter(UnicodeCategory cat) => cat is UnicodeCategory.UppercaseLetter
        or UnicodeCategory.LowercaseLetter or UnicodeCategory.TitlecaseLetter or UnicodeCategory.ModifierLetter
        or UnicodeCategory.OtherLetter or UnicodeCategory.LetterNumber;

    private static FrozenSet<string> DeriveImportedTypeNames()
    {
        var names = new HashSet<string>(StringComparer.Ordinal);
        var runtimeNamespaces = ImportedNamespaces.Where(static n => n != nameof(System)).ToHashSet(StringComparer.Ordinal);
        foreach (Type t in typeof(ICobolProgram).Assembly.GetExportedTypes())
            if (!t.IsNested && t.Namespace is { } ns && runtimeNamespaces.Contains(ns))
                names.Add(SimpleName(t));
        foreach (Type t in typeof(object).Assembly.GetExportedTypes())
            if (!t.IsNested && t.Namespace == nameof(System))
                names.Add(SimpleName(t));
        return names.ToFrozenSet(StringComparer.Ordinal);
    }

    /// <summary>
    /// Convert a COBOL word (or another name, such as an assembly simple name) to the base of a CLR name, the same for
    /// every backend: <see cref="IdentifierCharacters"/>, then a leading character an identifier cannot start with (a
    /// digit) gets an underscore prefix. The result may spell a C# keyword (<c>int</c>): a name a module declares is
    /// <see cref="Allocate"/>d from it in a scope that refuses one, and the base is a valid
    /// identifier part, so a prefix or suffix joined to it (<c>_redef_</c>, <c>_Record</c>) never breaks it, no
    /// <c>@</c> escape is appended, which would make <c>_redef_@int</c>.
    /// </summary>
    public static string Sanitize(string cobolName)
    {
        string s = IdentifierCharacters(cobolName);
        return s.Length == 0 || !IsIdentifierStartCharacter(s[0]) ? "_" + s : s;
    }

    /// <summary>The C# identifier of a COBOL word whose identity is the word, a class, interface, method, property,
    /// program or formal, where two spellings of one word name one thing (§2023:8.1.3.2 GR3 and GR4 b), the Annex C fold):
    /// <see cref="Sanitize"/> of the word's one upper-case spelling, <see cref="CobolNames.UpperFold"/>. The host's <c>ToUpperInvariant</c> would give an extended letter's lowercase spelling a second
    /// identifier, and at COBOL 2023 would give two different words (dotless i, final sigma) one.</summary>
    public static string WordIdentifier(string cobolWord) => Sanitize(CobolNames.UpperFold(cobolWord));

    /// <summary>The characters of a COBOL word as C# identifier characters, by an injective mapping: two
    /// different words never give one identifier, so <c>METHOD-ID. A-B</c> and <c>METHOD-ID. A_B</c> (two COBOL words,
    /// the underscore being a word character; ISO §2023:8.3.2.1) are two C# members, and modules <c>PAY-ROLL</c> and
    /// <c>PAY_ROLL</c> two namespaces. The mapping, character by character:
    /// <list type="bullet">
    ///   <item>a hyphen is an underscore, the common case, so the generated program reads like its source, except a
    ///     hyphen that is the first character or is followed by a lowercase <c>u</c>, which is escaped like the next
    ///     item (a COBOL word never begins with a hyphen, §2023:8.3.2.1, and an upper-folded word has no lowercase <c>u</c>;
    ///     a name kept as written, such as a lowercase data or paragraph name, does: <c>ws-user</c> is
    ///     <c>ws_u002D_user</c>, and so are the non-word strings <see cref="Sanitize"/> also maps, such as an assembly
    ///     name);</item>
    ///   <item>an underscore, and any character a C# identifier cannot hold, is written <c>_uXXXX_</c> by its code point
    ///     (upper-case hex): an extended letter of Annex B that C# does not accept (KATAKANA MIDDLE DOT U+30FB, a
    ///     supplementary-plane letter, whose surrogates Roslyn refuses in an identifier);</item>
    ///   <item>every other character is kept as written.</item>
    /// </list>
    /// So an underscore in the output is either a hyphen (never followed by <c>u</c>) or opens an escape (always followed
    /// by <c>u</c>, whose upper-case hex ends at the next underscore), and the input can be read back: the mapping is
    /// injective, which <c>IdentifierInjectivityTests</c> pins.</summary>
    public static string IdentifierCharacters(string cobolName)
    {
        System.Text.StringBuilder? sb = null;
        for (int i = 0; i < cobolName.Length; i++)
        {
            char c = cobolName[i];
            bool plainHyphen = c == '-' && i > 0 && (i + 1 == cobolName.Length || cobolName[i + 1] != 'u');
            if (plainHyphen || c == '_' || c == '-' || !IsIdentifierPartCharacter(c))
            {
                sb ??= new System.Text.StringBuilder(cobolName.Length + 8).Append(cobolName, 0, i);
                if (plainHyphen) { sb.Append('_'); continue; }
                bool pair = char.IsHighSurrogate(c) && i + 1 < cobolName.Length && char.IsLowSurrogate(cobolName[i + 1]);
                int cp = pair ? char.ConvertToUtf32(c, cobolName[++i]) : c;
                sb.Append("_u").Append(cp.ToString("X4")).Append('_');
            }
            else sb?.Append(c);
        }
        return sb?.ToString() ?? cobolName;
    }

    /// <summary>A type's name as C# source writes it: without a generic type's arity (<c>Func`1</c> is written <c>Func</c>).</summary>
    private static string SimpleName(Type t)
    {
        int tick = t.Name.IndexOf('`');
        return tick < 0 ? t.Name : t.Name[..tick];
    }

    /// <summary>The namespace every type a module emits lives in:
    /// <c>Cobol.&lt;S&gt;</c>, where <c>&lt;S&gt;</c> is the assembly simple name made one CLR
    /// identifier by <see cref="Sanitize"/> (each character an identifier cannot hold, <c>.</c> included,
    /// written <c>_uXXXX_</c>; a leading digit prefixed), so <c>PAY.V2.dll</c> is <c>Cobol.PAY_u002E_V2</c> and never
    /// meets a type <c>V2</c> in <c>Cobol.PAY</c>, and no emitted type lives directly in <c>Cobol</c>. Two COBOL
    /// assemblies one host references therefore never collide on a program or class name or on <c>__CobolModule</c>.
    /// A namespace is not allocated in a scope, so a segment may be a C# keyword (an assembly named <c>class</c> gives
    /// <c>Cobol.class</c>); the C# spelling of its declaration (<c>Cobol.@class</c>) is the C# back end's
    /// (<c>CSharpTypeText.Namespace</c>).</summary>
    public static ModuleNamespace ModuleNamespaceOf(string assemblySimpleName) =>
        new($"Cobol.{Sanitize(assemblySimpleName)}");

    /// <summary>Allocate <paramref name="baseName"/> (a <see cref="Sanitize"/>d word, or a synthesized base
    /// such as <c>_impliedRecordF</c>) in <paramref name="scope"/>: itself when it is free, else the smallest free
    /// <c>baseName_n</c>, n ≥ 2. The result is claimed, so a later allocation in the scope never returns it.</summary>
    public static string Allocate(string baseName, CsNameScope scope)
    {
        if (scope.TryClaim(baseName)) return baseName;
        int n = scope.LeastSuffix(baseName);
        while (!scope.TryClaim($"{baseName}_{n}")) n++;
        scope.NoteSuffix(baseName, n);
        return $"{baseName}_{n}";
    }
}

/// <summary>A module's namespace (<see cref="CsNames.ModuleNamespaceOf"/>).</summary>
/// <param name="ClrName">The metadata name a reflection lookup or an attribute string names (<c>Cobol.class</c>); the
/// C# back end spells it as C# source (<c>Cobol.@class</c>).</param>
public sealed record ModuleNamespace(string ClrName)
{
    /// <summary>The namespace of the types the runtime declares for the standard classes (§2023:16.1) and for a universal reference. No compiled module has it
    /// (<see cref="CsNames.ModuleNamespaceOf"/>), so a class the group defines under the name BASE is another type.</summary>
    public static ModuleNamespace Runtime { get; } = new(typeof(BASE).Namespace!);

    /// <summary>The module's registrar type, as metadata names it: what <c>[assembly: CobolRepository(Registrar = …)]</c>
    /// records and <c>RegisterModule</c> keys the run unit's registration set on.</summary>
    public string RegistrarClrName => $"{ClrName}.{RegistrarClass}";

    /// <summary>The registrar class's simple name.</summary>
    public const string RegistrarClass = "__CobolModule";

    /// <summary>The namespace the types of the module whose registrar type is <paramref name="registrar"/> live in (§2023:4.5), or
    /// null when <paramref name="registrar"/> names no registrar type: the one reading of a repository entry's registrar.</summary>
    public static ModuleNamespace? OfRegistrar(string? registrar)
    {
        string suffix = "." + RegistrarClass;
        return registrar is not null && registrar.EndsWith(suffix, StringComparison.Ordinal) ? new ModuleNamespace(registrar[..^suffix.Length]) : null;
    }

    /// <summary>The class that holds a main program's <c>Main</c>.</summary>
    public const string MainClass = "Program";

    /// <summary>The static class a back end may add for the group-atom tables. A name no COBOL word spells (a user word
    /// never begins with an underscore followed by a letter, ISO §2023:8.3.2.1), like the registrar's.</summary>
    public const string GroupAtomsClass = "__GroupAtoms";

    /// <summary>The static class a back end may add for what method resolution reads at run time (<c>MethodResolutionTable</c>), a name no COBOL word spells,
    /// like <see cref="GroupAtomsClass"/>.</summary>
    public const string MethodResolutionClass = "__MethodResolution";

    /// <summary>The static class a back end may add for the links to the members of other modules (<c>MethodLinkTable</c>), a name no COBOL word spells,
    /// like <see cref="GroupAtomsClass"/>.</summary>
    public const string MethodLinksClass = "__MethodLinks";

    /// <summary>The static class a back end may add for the masks of the module's edited items (<c>EditMaskTable</c>), a name no COBOL word spells,
    /// like <see cref="GroupAtomsClass"/>.</summary>
    public const string EditMasksClass = "__EditMasks";

    /// <summary>The type names every back end reserves in a module's namespace, whether
    /// or not it emits each: a program of one of these names is published under the same allocated name by every back
    /// end, so the names a host binds to do not depend on the back end that compiled the module.</summary>
    public static readonly IReadOnlyList<string> ReservedTypeNames = [RegistrarClass, MainClass, GroupAtomsClass, MethodResolutionClass, MethodLinksClass, EditMasksClass];
}

/// <summary>One CLR name scope (the members of one record struct, or of one program class): the names already
/// claimed in it, seeded with the scope's reserved names (<see cref="CsNames"/>). Names are allocated only through
/// <see cref="CsNames.Allocate"/>.</summary>
public sealed class CsNameScope
{
    /// <summary>The names every scope of a kind holds before it claims one: the kind's own members,
    /// <see cref="CsNames.ImportedTypeNames"/> and <see cref="CsNames.CSharpReservedKeywords"/>. Shared, never copied: a program with a thousand groups makes a thousand
    /// record-struct scopes.</summary>
    private readonly FrozenSet<string> _reserved;

    private readonly HashSet<string> _claimed;

    private CsNameScope(FrozenSet<string> reserved, IEnumerable<string> claimed)
    {
        _reserved = reserved;
        _claimed = new HashSet<string>(claimed, StringComparer.Ordinal);
    }

    /// <summary>What every scope kind reserves beyond its own members.</summary>
    private static readonly FrozenSet<string> EveryScopeReserved =
        CsNames.ImportedTypeNames.Union(CsNames.CSharpReservedKeywords).ToFrozenSet(StringComparer.Ordinal);

    private static readonly FrozenSet<string> RecordStructReserved =
        CsNames.RecordStructMembers.Union(EveryScopeReserved).ToFrozenSet(StringComparer.Ordinal);

    private static readonly FrozenSet<string> ProgramClassReserved =
        CsNames.ProgramClassMembers.Union(EveryScopeReserved).ToFrozenSet(StringComparer.Ordinal);

    private static readonly FrozenSet<string> HostEntryReserved =
        CsNames.HostEntryMembers.Union(EveryScopeReserved).ToFrozenSet(StringComparer.Ordinal);

    /// <summary>A record struct's member scope (<see cref="CsNames.RecordStructMembers"/> and
    /// <see cref="EveryScopeReserved"/>).</summary>
    public static CsNameScope RecordStruct() => new(RecordStructReserved, []);

    /// <summary>A program class's member scope (<see cref="CsNames.ProgramClassMembers"/> and
    /// <see cref="EveryScopeReserved"/>).</summary>
    public static CsNameScope ProgramClass() => new(ProgramClassReserved, []);

    /// <summary>A host-entry class's member scope (<see cref="CsNames.HostEntryMembers"/>), seeded with the class's
    /// own name, which no member may spell (CS0542). Its <c>Call</c>
    /// parameters are allocated in it too, so a parameter never shadows a published record type the body names.</summary>
    public static CsNameScope HostEntry(string className) => new(HostEntryReserved, [className]);

    /// <summary>A module namespace's type scope: the host-entry classes are allocated in
    /// it, seeded with every type name the module already declares there (<paramref name="reserved"/>, the
    /// registrar, the entry class, the atom table, the program classes and the OO classes and interfaces) and with
    /// <see cref="EveryScopeReserved"/>: a host class spelled like an imported type would capture that type's simple
    /// name for the whole namespace, since a namespace's own types win over a using directive's, and one spelled like a
    /// C# keyword could not be declared at all.</summary>
    public static CsNameScope ModuleTypes(IEnumerable<string> reserved) => new(EveryScopeReserved, reserved);

    /// <summary>Claim names this scope already holds from elsewhere.</summary>
    public void Reserve(IEnumerable<string> names) => _claimed.UnionWith(names);

    /// <summary>The scope of the containing program's class, null for any other scope: a base name takes a suffix past the last one it gave there (<see cref="LeastSuffix"/>).</summary>
    public CsNameScope? Outer { private get; set; }

    /// <summary>The names another scope holds that this one may not claim: the members of the containers' GLOBAL storage, bridged into this unit's class under their own names. A question, not a copy
    /// of them: a program contained in one of a thousand global items holds the few names it declares.</summary>
    public Func<string, bool> HeldOutside { private get; set; } = static _ => false;

    /// <summary>A scope that reserves no name: of the methods paragraphs become, and of the classes programs become. Their stems (<c>P_</c>, <c>_PRG_</c>) keep them from every reserved name.</summary>
    public static CsNameScope Unreserved() => new(FrozenSet<string>.Empty, []);

    /// <summary>The suffix <see cref="CsNames.Allocate"/> gave each base name last. A name once claimed stays claimed, so the smallest free suffix is past it, and a program of many sections that
    /// each hold a paragraph of one name asks each suffix once.</summary>
    private readonly Dictionary<string, int> _suffixes = new(StringComparer.Ordinal);

    /// <summary>The least suffix of <paramref name="baseName"/> that may be free: past the last one given here, and past the last one given in the nearest containing scope that gave one, which holds
    /// the suffixes below it (<see cref="HeldOutside"/>), so that programs nested deep that each declare one name ask each suffix once and not once for each level.</summary>
    internal int LeastSuffix(string baseName)
    {
        for (var scope = this; scope is not null; scope = scope.Outer)
            if (scope._suffixes.TryGetValue(baseName, out int last)) return last + 1;
        return 2;
    }

    /// <summary><see cref="CsNames.Allocate"/> gave <paramref name="baseName"/> the suffix <paramref name="n"/>.</summary>
    internal void NoteSuffix(string baseName, int n) => _suffixes[baseName] = n;

    /// <summary>Claim <paramref name="name"/> when it is free; false when the scope already holds it.</summary>
    internal bool TryClaim(string name) => !_reserved.Contains(name) && !HeldOutside(name) && _claimed.Add(name);
}
