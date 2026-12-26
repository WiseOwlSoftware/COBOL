// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The ONE home for every OO C# / file-key naming convention (P9 R8 — kills the four scattered
/// <c>__GET_</c>/<c>__SET_</c> accessor-name builders and the loose <c>__FACTORY</c>/band strings).
/// A LEADING <c>__</c> cannot begin a COBOL-derived name (§2023:8.3.2.1: "The hyphen or underscore shall not appear as the
/// first or last character in such words", so <see cref="DataItem.Sanitize"/> never yields a leading <c>__</c>), so a
/// name that BEGINS with one of these tags never collides with a user name — the §2023:8.4.5/§2023:11.7.4 GR1a
/// implementor-defined externalized-name license. ⛔ A <c>__</c> INSIDE or AT THE END of a name is no such guarantee:
/// the word mapping writes each hyphen as an underscore, so <c>X--FACTORY</c> is <c>X__FACTORY</c>.
/// Every name synthesized from a user word is therefore a PREFIX family, never a suffix.
/// The file-connector key bands are not here: the runtime reads them back, so they are declared once in the runtime
/// (<see cref="Runtime.IO.FileRegistryKey"/>) and qualified by <see cref="FileConnectorKey"/>.
/// </summary>
public static class NamingConvention
{
    /// <summary>The factory singleton class of the class whose C# name is <paramref name="classClrName"/> (brief D11 —
    /// <c>__FACTORY_FOO</c>, a REAL sibling class; the runtime's standard class BASE is <c>__FACTORY_BASE</c>). A
    /// prefix family, so no class-name can spell it: the suffix form <c>FOO__FACTORY</c> it replaced was also the
    /// spelling of the legal class-name <c>FOO--FACTORY</c>.
    /// <para>A class IMPORTED from another assembly is named by its full CLR name under <c>global::</c>
    /// (<c>global::Cobol.LIB.LEDGER</c>; DESIGN-external-repository §10.1, §10.2), and its factory is the sibling in the
    /// SAME namespace, so the prefix goes on the last segment: <c>global::Cobol.LIB.__FACTORY_LEDGER</c>.</para></summary>
    public static string FactoryClassName(string classClrName)
    {
        int last = classClrName.LastIndexOf('.');
        return last < 0 ? FactoryClassPrefix + classClrName
            : classClrName[..(last + 1)] + FactoryClassPrefix + classClrName[(last + 1)..];
    }

    /// <summary>The name generated code gives a class of ANOTHER module (DESIGN-external-repository §10.1, §10.2): the type
    /// <paramref name="clrName"/> in <paramref name="module"/>, rooted at <c>global::</c> so no namespace or type of the importing
    /// module can capture it (<c>global::Cobol.LIB.LEDGER</c>).</summary>
    public static string ImportedTypeName(ModuleNamespace module, string clrName) =>
        $"{ImportedTypeRoot}{CsNames.CSharpNamespace(module)}.{clrName}";

    private const string ImportedTypeRoot = "global::";

    /// <summary>Whether <paramref name="clrName"/> is a name <see cref="ImportedTypeName"/> gives: a type of another module.</summary>
    public static bool IsImportedTypeName(string clrName) => clrName.StartsWith(ImportedTypeRoot, StringComparison.Ordinal);

    /// <summary>The <see cref="FactoryClassName"/> family's tag.</summary>
    public const string FactoryClassPrefix = "__FACTORY_";

    /// <summary>The class INTERFACE of a carried class (<c>OoClassSymbol.IsCarried</c>): the type of a reference
    /// to the class, which the class and every copy of it implement, so an object of a subclass that carries the class
    /// as a copy is one of its objects (§2002:9.3.9). The <see cref="FactoryClassName"/> placement rule: an imported
    /// class's interface is its sibling in the same namespace.</summary>
    public static string ClassInterfaceName(string classClrName) => OnLastSegment(classClrName, ClassInterfacePrefix);

    /// <summary>The FACTORY interface of a carried class: the type of a FACTORY OF reference to it (§2023:13.18.60.4 GR22d.1.a).</summary>
    public static string FactoryInterfaceName(string classClrName) => OnLastSegment(classClrName, FactoryInterfacePrefix);

    /// <summary>The <see cref="ClassInterfaceName"/> family's tag.</summary>
    public const string ClassInterfacePrefix = "__CLASSIF_";

    /// <summary>The <see cref="FactoryInterfaceName"/> family's tag (no <see cref="FactoryClassPrefix"/> name begins with it:
    /// that tag ends in an underscore where this one has an I).</summary>
    public const string FactoryInterfacePrefix = "__FACTORYIF_";

    /// <summary>The class or interface that the type <paramref name="clrName"/> belongs to, without its namespace, as a message names it: the class of a factory half, of a class interface or of a factory interface.</summary>
    public static string ClassOfType(string clrName)
    {
        string name = clrName[(clrName.LastIndexOf('.') + 1)..];
        return ((string[])[FactoryClassPrefix, ClassInterfacePrefix, FactoryInterfacePrefix]).FirstOrDefault(p => name.StartsWith(p, StringComparison.Ordinal)) is { } prefix ? name[prefix.Length..] : name;
    }

    /// <summary>The emitted type of the <paramref name="index"/>-th (1-based) copy a class carries of a superclass's
    /// definitions (<c>OoClassSymbol.CopiedSuperclasses</c>; §2002:9.3.9 NOTE): <c>__COPY_2_FOO</c>. The index,
    /// not the superclass's name, makes it unique, because a class-name may itself contain <c>__</c>. Its factory half is
    /// <see cref="FactoryClassName"/> of it. An imported class's name keeps its namespace (a SUPER in an importing module reaches a
    /// copy that class's module emitted).</summary>
    public static string CopyClassName(string classClrName, int index) => OnLastSegment(classClrName, $"{CopyClassPrefix}{index}_");

    /// <summary>The <see cref="CopyClassName"/> family's tag.</summary>
    public const string CopyClassPrefix = "__COPY_";

    /// <summary>The non-virtual C# name under which a type of a class's emitted derivation renders a SUPER TARGET, the method a
    /// SUPER call selects and reaches by no base call (<c>OoClassSymbol.SuperTargets</c>), and the name under which
    /// a class whose module publishes its repository record renders every method, so a module that imports it reaches the body
    /// too: <c>__SUPER_3_FOO_M1</c> for method <c>M1</c> of class <c>FOO</c>. Part of the SUPER contract
    /// (DESIGN-external-repository §6.2): a module that imports <paramref name="owner"/> spells the name as the owner's module did,
    /// so it is formed from what both modules know of the class alike, its externalized name (<see cref="SuperClassKey"/>).</summary>
    public static string SuperTargetName(OoClassSymbol owner, string methodClrName) => SuperName(SuperTargetPrefix, owner, methodClrName);

    /// <summary>The <see cref="SuperTargetName"/> family's tag.</summary>
    public const string SuperTargetPrefix = "__SUPER_";

    /// <summary>The C# name of a class's SUPER ENTRY for one method-name (<c>OoClassSymbol.SuperEntries</c>): the
    /// virtual member through which an UNQUALIFIED SUPER in the class's method bodies dispatches on the runtime class
    /// (§2023:8.4.3.8.4 GR3), <c>__SUPERCALL_3_FOO_M1</c> for <c>SUPER "M1"</c> in class <c>FOO</c>, where <c>M1</c> is the C#
    /// name of the method the class's superclass resolves the name to (<c>OoMethodSymbol.ClrName</c>). A module that imports the
    /// class overrides it by this name, so the class is named by its externalized name (<see cref="SuperClassKey"/>), as in
    /// <see cref="SuperTargetName"/>.</summary>
    public static string SuperEntryName(OoClassSymbol containing, string methodClrName) => SuperName(SuperEntryPrefix, containing, methodClrName);

    /// <summary>What an unqualified SUPER in a method of <paramref name="containing"/> goes by when the class of the object makes its search (<see cref="MethodSearchByName.Key"/>):
    /// the entry name's words after a space, which no method's dispatch key begins with.</summary>
    public static string SuperSearchKey(OoClassSymbol containing, string dispatchKey) => " " + SuperName(SuperEntryPrefix, containing, dispatchKey);

    /// <summary>The word of a SUPER target or entry name that names its class: the class's EXTERNALIZED name in its one upper-case
    /// spelling (<see cref="CobolNames.UpperFold"/>, the fold <c>ExternalizedNames.Same</c> compares by, edition-independent), written
    /// by the injective <see cref="DataItem.IdentifierCharacters"/>. Never the C# type name: two classes in two modules may share one
    /// (<c>QX AS "QX-ONE"</c> and <c>QX AS "QX-TWO"</c>, each <c>QX</c> in its own namespace), and when both are on one lineage a
    /// subclass would declare two members of one name (Roslyn CS0111 on legal source). Two classes of
    /// one run unit never share an externalized name (§2023:8.3.2.2: source elements naming the same externalized name refer to the
    /// same instance; §2023:9.3.12 for two expansions), so two classes of one lineage never share a key.</summary>
    internal static string SuperClassKey(OoClassSymbol cls) => DataItem.IdentifierCharacters(CobolNames.UpperFold(cls.ExternalizedName));

    /// <summary><paramref name="prefix"/>, the class key's length, the key and the method's C# name: the length keeps the name
    /// injective when the key or the method name contains an underscore.</summary>
    private static string SuperName(string prefix, OoClassSymbol cls, string methodClrName)
    {
        string key = SuperClassKey(cls);
        return $"{prefix}{key.Length}_{key}_{methodClrName}";
    }

    /// <summary>The <see cref="SuperEntryName"/> family's tag (no <see cref="SuperTargetPrefix"/> name begins with it: that tag
    /// ends in an underscore where this one has a C).</summary>
    public const string SuperEntryPrefix = "__SUPERCALL_";

    private static string OnLastSegment(string clrName, string prefix)
    {
        int last = clrName.LastIndexOf('.');
        return last < 0 ? prefix + clrName : clrName[..(last + 1)] + prefix + clrName[(last + 1)..];
    }

    /// <summary>The C# name of a method SLOT spelled like a type that declares one of its members — the class of the
    /// method, of an override of it, or the interface of a prototype it implements (a C# member may not be named like
    /// its enclosing type, CS0542; the method-name and the class-name sit in different source elements, so the COBOL is
    /// legal — <c>OverrideResolver.NameMethodSlots</c>). A prefix family: a <c>_M</c> suffix would also be the
    /// spelling of the method-name <c>FOO-M</c> beside it (CS0111).</summary>
    public static string ClassNamedMethodName(string methodClrName) => ClassNamedMethodPrefix + methodClrName;

    /// <summary>The <see cref="ClassNamedMethodName"/> family's tag.</summary>
    public const string ClassNamedMethodPrefix = "__method_";

    /// <summary>⛔ THE C# NAME OF A METHOD THAT HAS A PARAMETER OR A RETURNING ITEM: its name and the digest of their descriptions (<c>MethodSignatureKey.Digest</c>), <c>SHOW_s1a2b3c4d5e6f7081</c>. A module compiled against
    /// another description names another method, so the CLR does not find it and the invocation answers as §2023:9.3.6 6) does, where the CLR signature alone would be the same for <c>PIC 9(4)</c>
    /// and <c>PIC 9(2)V99</c> (DESIGN-external-repository §15.4). No name of a user-defined word ends so: those are in upper case.</summary>
    public static string DescribedMethodName(string methodClrName, string digest) => digest.Length == 0 ? methodClrName : $"{methodClrName}_s{digest}";

    /// <summary>The factory singleton field (§2023:9.3.14.2 — "created before it is first referenced").</summary>
    public const string FactoryInstanceField = "__Instance";

    /// <summary>The pinned accessor-roster name of a property GET method (§2023:11.7.4 GR1a —
    /// <c>__GET_&lt;P&gt;</c>; override/0829/implements machinery applies to accessors unchanged).</summary>
    public static string GetAccessorName(string propertyName) =>
        "__GET_" + AccessorSuffix(propertyName);

    /// <summary>The pinned accessor-roster name of a property SET method (<c>__SET_&lt;P&gt;</c>).</summary>
    public static string SetAccessorName(string propertyName) =>
        "__SET_" + AccessorSuffix(propertyName);

    /// <summary><c>&lt;P&gt;</c> of an accessor name: the property-name's one upper-case spelling
    /// (<see cref="CobolNames.UpperFold"/>, the Annex C fold) written by <see cref="DataItem.IdentifierCharacters"/> ALONE. The
    /// prefix already keeps the name off every C# keyword and every leading digit, so <see cref="DataItem.Sanitize"/>'s two
    /// guards (the underscore of a digit-leading word, the verbatim <c>@</c> of a keyword) have nothing to guard here, and
    /// they made the emitted name (<c>__GET__1LONG</c>) differ from the documented one (docs/CONFORMANCE.md DOC-A.1-121,
    /// <c>__GET_1LONG</c>) for a property-name that starts with a digit.</summary>
    private static string AccessorSuffix(string propertyName) =>
        DataItem.IdentifierCharacters(CobolNames.UpperFold(propertyName));

    // ── COBOL-word-derived synthesized C# names ────────────────────────────────────────────
    // A synthesized member whose C# name EMBEDS a user-defined word lives in the same identifier space as the
    // emitter's own fixed `__X` members (`__N` the paragraph count, `__pc`, `__V`, `__NEW`, `__PROP`, …). A family
    // is collision-free only when it carries a NON-EMPTY TAG that no fixed emitter name starts with: the bare
    // `"__" + WORD` shape (the old method-formal parameter name) let a LINKAGE formal named N become `__N` and
    // shadow the paragraph-count constant (CS1628 inside the dispatch local function). The families are listed
    // ONCE here; every emitter-fixed `__X` literal in the compiler sources falls outside every family, and no
    // other site derives a `__` name from a user word.

    /// <summary>Every COBOL-word-derived family prefix. Adding a family = one entry.</summary>
    public static readonly IReadOnlyList<string> CobolWordDerivedPrefixes =
    [
        FormalParameterPrefix, AddressCarrierPrefix, InstanceFileKeyPrefix, CapacityRegisterPrefix,
        DebugRegisterPrefix, SumCounterPrefix, "__GET_", "__SET_", FactoryClassPrefix, ClassNamedMethodPrefix,
        ClassInterfacePrefix, FactoryInterfacePrefix, CopyClassPrefix, SuperTargetPrefix, SuperEntryPrefix,
    ];

    /// <summary>A method formal's C# <c>ref</c> parameter (the carrier; the body reads the capturable LOCAL
    /// named <see cref="DataItem.ClrName"/>, and a C# local may not shadow a parameter — CS0136).</summary>
    public const string FormalParameterPrefix = "__formal_";
    /// <summary>A BASED record's address carrier field (ALLOCATE / SET ADDRESS OF).</summary>
    public const string AddressCarrierPrefix = "__addr_";
    /// <summary>A method-scope file's per-object connector-key field.</summary>
    public const string InstanceFileKeyPrefix = "__fkey_";
    /// <summary>An OCCURS DYNAMIC CAPACITY register.</summary>
    public const string CapacityRegisterPrefix = "__cap_";
    /// <summary>A DEBUG-ITEM register.</summary>
    public const string DebugRegisterPrefix = "__dbg_";
    /// <summary>A report SUM counter register.</summary>
    public const string SumCounterPrefix = "__sum_";

    /// <summary>A method formal's C# parameter name (uppercased word; the method's binder uniquifies).</summary>
    public static string FormalParameterName(string cobolWord) =>
        FormalParameterPrefix + DataItem.WordIdentifier(cobolWord);

    /// <summary>A BASED record's address-carrier field name, spelled from the root's CLR name — the unit-unique STEM
    /// (<c>LinkageBinder.InheritedMemberNamesOf</c>), never its COBOL word: a contained program's own BASED <c>B</c>
    /// and a container's GLOBAL BASED <c>B</c> (bridged into the same class) are one word but two stems (<c>B</c>,
    /// <c>B_2</c>), and a word-keyed name made them one member (CS0102; wave 69 Z). An allocated stem is never a C#
    /// keyword and carries no <c>@</c> (<see cref="CsNames.CSharpReservedKeywords"/>).</summary>
    public static string AddressCarrierName(string rootClrName) => AddressCarrierPrefix + rootClrName;

    /// <summary>The name of the emitted object field that holds an object's own key of <paramref name="file"/>'s connector
    /// (<see cref="FileConnectorKey.IsPerObject"/>); null for a file whose key is the same for the whole run unit.</summary>
    public static string? InstanceFileKeyName(FileModel file) =>
        file.ConnectorKey.IsPerObject ? InstanceFileKeyPrefix + DataItem.Sanitize(file.CobolName) : null;

    /// <summary>An OCCURS DYNAMIC table's CAPACITY register name (keyed on the table's own C# name).</summary>
    public static string CapacityRegisterName(string tableClrName) => CapacityRegisterPrefix + tableClrName;

    /// <summary>A DEBUG-ITEM register name (<c>DEBUG-ITEM</c>, <c>DEBUG-LINE</c>, …).</summary>
    public static string DebugRegisterName(string registerWord) => DebugRegisterPrefix + DataItem.Sanitize(registerWord);

    /// <summary>A report SUM counter register (report-name + the entry's ordinal in the RD).</summary>
    public static string SumCounterName(string reportName, int ordinal) =>
        $"{SumCounterPrefix}{DataItem.Sanitize(reportName)}_{ordinal}";
}
