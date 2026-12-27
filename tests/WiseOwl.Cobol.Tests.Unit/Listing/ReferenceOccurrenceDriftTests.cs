// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Symbols;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// ⛔ THE SYMBOL TABLE'S OCCURRENCES ARE COMPLETE AND TRUE (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Guards"): the two
/// invariants the cross-reference stands on, held with no list of resolve paths.
/// <list type="bullet">
/// <item><b>Completeness, independent of path.</b> Every program of the corpus is parsed and bound with its references recorded, its parse
/// tree is walked, and each name slot's class is read from the label the grammar gives it (step 7a's labels, the element label's PREFIX):
/// each <c>ref</c> node has EXACTLY one occurrence at its first token's position, each <c>def</c> node's name is an entry of the table,
/// and an <c>nn</c> or <c>name</c> node has none of its own. A <c>qual</c> node may have one: a qualifier of a data-name is part of the
/// reference it qualifies, and a word parsed as a qualifier can name what the binder identifies by itself (the object of an object property,
/// the file or report of a register, the alphabet of a range). A reference rule's head slot is the occurrence of the
/// label on the transition INTO the rule, so it is counted once, there. Every occurrence recorded stands at a <c>ref</c> or <c>qual</c> node: a
/// resolve path that reaches a symbol without the table, a double record and a position recorded wrongly are each red, whatever the path.
/// A slot whose class depends on resolution (a function-name that may be an intrinsic, a RAISING word that may be an exception-name, an
/// ASSIGN target that may be a device-name) counts only when the word
/// identified a symbol: there an occurrence is admitted, never demanded.</item>
/// <item><b>Pairing.</b> Every store position a statement's written operands occupy (<c>BoundStores.StorePositionsOf</c>) pairs with an
/// occurrence of that statement, through the place instance the reference's builder linked to it (<c>EntryStore.UnpairedStorePositions</c>
/// is empty), so the day a binder rebuilds a linked place by value the pairing is red.</item>
/// </list>
/// <para>The corpus is every NIST CCVS program the golden run compiles (a green or divergent row of <c>tests/nist/corpus.tsv</c>), at its
/// own edition, as <c>SequencePointCoverageDriftTests</c> reads it: every verb of every 1985 module; and, for the names and verbs of the
/// later editions, the conformance-suite programs <c>occurrence-corpus.tsv</c> beside this file lists with the edition each is compiled
/// at. The list is fixed, so a change of the suite does not change what is asked: a program of it writes each name slot and each
/// statement the two invariants hold for. DESIGN-listing section 6.7.1 names the slots no program can show, and why. The test is in the Unit
/// assembly, which reads the generated parser's label fields (as <c>GrammarNameSlotDriftTests</c> does) and the driver's internal front end.</para>
/// </summary>
public sealed class ReferenceOccurrenceDriftTests
{
    private static readonly GrammarNameSlots.Analysis Grammar = new(typeof(CobolParserCore));
    private static readonly HashSet<string> ReferenceRules = [.. Grammar.ReferenceRules];

    /// <summary>The rules whose slot's class depends on resolution (section 6.7.1, "Where the class depends on resolution").</summary>
    private static readonly HashSet<string> ResolutionDependent = ["functionName", "raisingTarget", "assignTarget", "rerunTarget"];

    /// <summary>One written name slot: where it stands (the resultant line and column of its first token), its class prefix, the rule
    /// that holds it and its label, and whether an occurrence is only admitted there.</summary>
    internal readonly record struct Slot(int Line, int Column, string Prefix, string Rule, string Label, bool Optional, string Word);

    /// <summary>Whether a labelled node writes no name: the alternative its rule matched is an element labelled <c>nn</c> (a literal
    /// beside a constant-name, a class word beside a class-name, a keyword beside a file-name). A special register's reference
    /// (<c>LINAGE-COUNTER</c>, <c>LINE-COUNTER</c>, <c>PAGE-COUNTER</c>) writes the register's name, which no label marks.</summary>
    private static bool NamesNothing(ParserRuleContext node)
    {
        if (node.Start.Type is CobolParserCore.LINAGE_COUNTER or CobolParserCore.LINE_COUNTER or CobolParserCore.PAGE_COUNTER) return false;
        // A reference rule writes a name only when the path it matched BEGINS with its head slot (an integer operand's literal, a USE
        // phrase's INPUT keyword is no name).
        if (ReferenceRules.Contains(CobolParserCore.ruleNames[node.RuleIndex]))
            return !LabelFields(node.GetType()).Any(f => PrefixOf(f.Name) is "ref" or "name"
                && f.GetValue(node) switch { ParserRuleContext c => c.Start.TokenIndex, IToken t => t.TokenIndex, _ => -1 } == node.Start.TokenIndex);
        foreach (var field in LabelFields(node.GetType()))
            if (PrefixOf(field.Name) == "nn"
                && field.GetValue(node) switch { ParserRuleContext c => c.Start.TokenIndex, IToken t => t.TokenIndex, _ => -1 } == node.Start.TokenIndex)
                return true;
        // A name rule whose matched element is itself a name rule: ask the element.
        return node.ChildCount == 1 && node.GetChild(0) is ParserRuleContext only && NamesNothing(only);
    }

    /// <summary>The word a labelled node writes first (its first token's text).</summary>
    private static string Word(ParserRuleContext node) => node.Start.Text;

    /// <summary>Every classified slot of <paramref name="tree"/>, read from the labels.</summary>
    internal static List<Slot> Slots(IParseTree tree)
    {
        var slots = new List<Slot>();
        Walk(tree, slots);
        return slots;
    }

    /// <summary>The constant-names a PICTURE character-string writes as a repetition (<c>X(K)</c>, §2023:13.10.3 SR2). The grammar reads the
    /// character-string as one token, so no label marks them.</summary>
    private static IEnumerable<Slot> PictureConstants(IToken token) =>
        token.Type != CobolParserCore.PIC_STRING ? []
        : Regex.Matches(token.Text, @"\(([^()]*[A-Za-z][^()]*)\)").Select(m => m.Groups[1])
            .Select(name => new Slot(token.Line, token.Column + name.Index, "ref", "pictureClause", "PIC_STRING", Optional: false, name.Value));

    /// <summary>Where each word of <paramref name="tree"/> stands.</summary>
    private static Dictionary<(int Line, int Column), string> Words(IParseTree tree)
    {
        var words = new Dictionary<(int, int), string>();
        var stack = new Stack<IParseTree>([tree]);
        while (stack.Count > 0)
        {
            var node = stack.Pop();
            if (node is ITerminalNode { Symbol: var token }) words.TryAdd((token.Line, token.Column), token.Text);
            for (int i = 0; i < node.ChildCount; i++) stack.Push(node.GetChild(i));
        }
        return words;
    }

    private static void Walk(IParseTree node, List<Slot> slots)
    {
        if (node is ITerminalNode terminal) slots.AddRange(PictureConstants(terminal.Symbol));
        if (node is not ParserRuleContext context) return;
        string rule = CobolParserCore.ruleNames[context.RuleIndex];
        foreach (var field in LabelFields(context.GetType()))
        {
            string prefix = PrefixOf(field.Name);
            if (prefix is "name" or "nn") continue;
            // The object an object-view is written over after `A OF` is a qualifier when `A OF G` names a data item (§2023:8.4.3.1.4 GR1).
            bool qualifier = prefix == "qual" || context.Parent is CobolParserCore.ObjectViewContext { Parent: CobolParserCore.PropertyObjectContext };
            switch (field.GetValue(context))
            {
                case ParserRuleContext labelled:
                    // A reference rule's head is the occurrence of the label on the transition into the rule, not its own.
                    if (prefix == "ref" && ReferenceRules.Contains(rule) && labelled.Start.TokenIndex == context.Start.TokenIndex) break;
                    // A label in a loop holds its last iteration; the earlier ones are the siblings the same ATN state invoked.
                    foreach (var child in context.children.OfType<ParserRuleContext>().Where(c => c.invokingState == labelled.invokingState))
                        if (!NamesNothing(child))
                            slots.Add(new Slot(child.Start.Line, child.Start.Column, prefix, rule, field.Name,
                                qualifier || ResolutionDependent.Contains(CobolParserCore.ruleNames[child.RuleIndex]), Word(child)));
                    break;
                case IToken token:
                    if (prefix == "ref" && ReferenceRules.Contains(rule) && token.TokenIndex == context.Start.TokenIndex) break;
                    slots.Add(new Slot(token.Line, token.Column, prefix, rule, field.Name, qualifier, token.Text));
                    break;
            }
        }
        foreach (var child in context.children ?? [])
            Walk(child, slots);
    }

    private static readonly Dictionary<Type, FieldInfo[]> s_fields = [];

    private static FieldInfo[] LabelFields(Type context)
    {
        lock (s_fields)
        {
            if (!s_fields.TryGetValue(context, out var fields))
                s_fields[context] = fields = [.. context.GetFields(BindingFlags.Public | BindingFlags.Instance).Where(f => GrammarNameSlots.IsClassified(f.Name))];
            return fields;
        }
    }

    private static bool IsFiller(string word) => WiseOwl.Cobol.Runtime.CobolNames.UpperFold(word) == "FILLER";

    private static string PrefixOf(string label) => GrammarNameSlots.Prefixes.First(p => label.StartsWith(p, StringComparison.Ordinal));

    /// <summary>What the entries of a compilation are named, and where they stand.</summary>
    internal sealed record EntryNames(HashSet<string> Names, HashSet<(int Line, int Column)> Positions);

    /// <summary>Parse and bind <paramref name="options"/>'s source as the driver does, its references recorded: the tree, the occurrences
    /// (each with its entry's class and name), the entries, the unpaired store positions, and the bind's errors.</summary>
    internal static (CobolParserCore.CompilationGroupContext Tree, List<(SymbolOccurrence Occurrence, NameClass Class, string Name)> Occurrences,
        EntryNames Entries, IReadOnlyList<(SymbolPosition Statement, string Verb, string Operand)> Unpaired, IReadOnlyList<string> Errors)
        Bind(CompilerDriver.Options options)
    {
        var frontend = CompilerDriver.NewFrontend(options, new Frontend.Common.CompilationInputs(), recordsListing: false);
        var diagnostics = new DiagnosticBag();
        var parsed = frontend.Parse(options.SourcePath, diagnostics);
        var tree = parsed.Tree;
        Assert.False(diagnostics.HasErrors, string.Join("\n", diagnostics.Diagnostics));
        Assert.NotNull(tree);
        var edition = new EditionContext(options.Edition) { RecordsReferences = true, VerifiesStorePairing = true };
        var binder = new CompilationGroupBinder();
        binder.Bind(tree!, edition, parsed.Directives);
        var store = binder.Session.Elements.Entries;
        var occurrences = store.Occurrences().Select(o => (o.Occurrence, store[o.Entry].Class, store[o.Entry].Name)).ToList();
        var entries = new EntryNames([], []);
        for (int id = 1; id <= store.Count; id++)
        {
            var entry = store[new SymbolId(id)];
            entries.Names.Add(WiseOwl.Cobol.Runtime.CobolNames.UpperFold(entry.Name));
            entries.Positions.Add((entry.At.Line, entry.At.Column));
        }
        return (tree!, occurrences, entries, store.UnpairedStorePositions, edition.Diagnostics);
    }

    /// <summary>The completeness oracle's verdict on one program: each <c>ref</c> slot with no occurrence, each occurrence at no
    /// <c>ref</c> slot, each <c>def</c> slot on a line no entry is declared on, and each unpaired store position.</summary>
    internal static List<string> Findings(CompilerDriver.Options options)
    {
        var (tree, occurrences, entries, unpaired, errors) = Bind(options);
        Assert.True(errors.Count == 0, string.Join("\n", errors));
        var slots = Slots(tree);
        var words = Words(tree);
        var findings = new List<string>();
        var recorded = occurrences.GroupBy(o => (o.Occurrence.At.Line, o.Occurrence.At.Column)).ToDictionary(g => g.Key, g => g.ToList());
        // A second property method of one property-name refers to the property the first defines, and the word a REPOSITORY specifier declares
        // refers to the definition it names, when the group or the external repository holds one.
        var refs = slots.Select(s => IsAlsoReference(s) ? s with { Prefix = "ref", Optional = true } : s)
            .Where(s => s.Prefix is "ref" or "qual" or GrammarNameSlots.LiteralPrefix).GroupBy(s => (s.Line, s.Column)).ToDictionary(g => g.Key, g => g.ToList());
        foreach (var (at, slot) in refs)
            if (!recorded.ContainsKey(at) && !slot.All(s => s.Optional || IsFunctionReference(s)))
                findings.Add($"ref slot {slot[0].Rule}.{slot[0].Label} at {at.Line}:{at.Column} has no occurrence");
        foreach (var (at, found) in recorded)
            // A constant-name may be written wherever a literal is (§2023:13.10.3 SR2), where the grammar labels a literal: it is held to its word.
            if (!refs.ContainsKey(at) && !(found[0].Class == NameClass.Constant && words.TryGetValue(at, out var word)
                && WiseOwl.Cobol.Runtime.CobolNames.UpperFold(word) == WiseOwl.Cobol.Runtime.CobolNames.UpperFold(found[0].Name)))
                findings.Add($"occurrence of {found[0].Class} '{found[0].Name}' at {at.Line}:{at.Column} stands at no ref slot");
        // A definition's entry stands where section 6.6 places it (a data entry at its level-number, an index-name on its table's line,
        // a program at its first token), so a def slot is held to its NAME: the table entered a name of that spelling.
        foreach (var slot in slots.Where(s => s.Prefix == "def" && !entries.Names.Contains(WiseOwl.Cobol.Runtime.CobolNames.UpperFold(s.Word.Trim('"', '\''))) && !IsFiller(s.Word)))
            findings.Add($"def slot {slot.Rule}.{slot.Label} '{slot.Word}' at {slot.Line}:{slot.Column} entered no entry of its name");
        // The entry of a REPOSITORY specifier stands at its word, whatever else has the name. A specifier of a parameter-name is a reference to it,
        // and one that repeats another refers to the first.
        foreach (var slot in slots.Where(s => s is { Rule: "repositoryEntry", Prefix: "def" }
            && !entries.Positions.Contains((s.Line, s.Column)) && !recorded.ContainsKey((s.Line, s.Column))))
            findings.Add($"def slot {slot.Rule}.{slot.Label} '{slot.Word}' at {slot.Line}:{slot.Column} is no entry of its own and refers to none");
        // An intrinsic function that a REPOSITORY entry names is written without the word FUNCTION, as a data-name is (§2023:8.4.3.2.3 SR2).
        bool IsFunctionReference(Slot slot) => slot.Label.StartsWith("refDataReference", StringComparison.Ordinal)
            && WiseOwl.Cobol.Runtime.CobolNames.UpperFold(slot.Word) is var name && !entries.Names.Contains(name) && IntrinsicCatalog.TryGet(name, out _);
        foreach (var (statement, verb, operand) in unpaired)
            findings.Add($"{verb} at {statement.Line}:{statement.Column} stores into '{operand}' through a place linked to no occurrence of it");
        return findings;
    }

    private static bool IsAlsoReference(Slot slot) => slot.Prefix == "def"
        && (slot.Rule == "repositoryEntry" || slot is { Rule: "methodPropertySelector", Label: "defPropertyName1" });

    [Theory]
    [MemberData(nameof(SequencePointCoverageDriftTests.NistPrograms), MemberType = typeof(SequencePointCoverageDriftTests))]
    public void EveryWrittenReferenceIsRecorded_OnceAtItsPosition_AndEveryStorePairs(string program)
    {
        var options = new CompilerDriver.Options(TestRepo.Nist("programs", program + ".cob"), EditionInfo.Of(85),
            Path.Combine(Path.GetTempPath(), "wiseowl-xref-oracle", program + ".dll"), NistTestName: program);
        var findings = Findings(options);
        Assert.True(findings.Count == 0, $"{program}: {findings.Count} findings\n" + string.Join("\n", findings.Take(30)));
    }

    /// <summary>The conformance-suite programs of the corpus, each with its edition.</summary>
    public static TheoryData<int, string> SuitePrograms()
    {
        var data = new TheoryData<int, string>();
        foreach (var line in File.ReadLines(TestRepo.At("tests", "WiseOwl.Cobol.Tests.Unit", "Listing", "occurrence-corpus.tsv")))
            if (line.Split('\t') is [var year, var path]) data.Add(int.Parse(year, System.Globalization.CultureInfo.InvariantCulture), path);
        return data;
    }

    /// <summary>How the suite compiles its program <paramref name="path"/> at <paramref name="year"/>: in the reference format its case block is
    /// written in, free form when the block opens in column 1 (conformance-suite/README.md, "Adding a test").</summary>
    internal static CompilerDriver.Options SuiteOptions(string path, int year) => new(path, EditionInfo.Of(year),
        Path.Combine(Path.GetTempPath(), "wiseowl-xref-oracle", Path.GetFileNameWithoutExtension(path) + ".dll"),
        SourceFormat: File.ReadLines(path).First().StartsWith("*>---", StringComparison.Ordinal)
            ? Frontend.Preprocessor.InitialReferenceFormat.Free : Frontend.Preprocessor.InitialReferenceFormat.Fixed);

    [Theory]
    [MemberData(nameof(SuitePrograms))]
    public void EveryWrittenReferenceOfTheLaterEditions_IsRecordedOnce_AndEveryStorePairs(int year, string program)
    {
        var findings = Findings(SuiteOptions(TestRepo.Within("conformance-suite/cases/", program), year));
        Assert.True(findings.Count == 0, $"{program} at {year}: {findings.Count} findings\n" + string.Join("\n", findings.Take(30)));
    }
}
