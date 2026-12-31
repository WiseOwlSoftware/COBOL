// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.CommandLine;
using System.Reflection;
using System.Text.Encodings.Web;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using FrontendDescriptor = WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptor;
using FrontendDescriptors = WiseOwl.Cobol.Frontend.Diagnostics.DiagnosticDescriptors;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE FACTS THE DOCUMENTS STATE ABOUT THE COMPILER ARE ONE FILE, HELD EQUAL TO THE COMPILER HERE. No compiler test opens a
/// Markdown file, so a document that states a number, a name list or an option set the compiler holds is checked by
/// <c>scripts/doc_audits.py</c> against <c>tests/doc-facts/compiler-facts.json</c>, and this class is the other half: a compiler
/// change that moves a documented fact is red here until the file is regenerated, and the regenerated file makes the audit judge the
/// document (an option, an exit status or an environment variable without its row in the manual is a finding there).
/// <para>Regenerate with <c>WISEOWL_COBOL_WRITE_DOC_FACTS=1 dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter
/// "FullyQualifiedName~DocumentedFactsDriftTests"</c>. The file is sorted, so a diff shows exactly the fact that moved.</para>
/// </summary>
public sealed class DocumentedFactsDriftTests
{
    private static readonly JsonSerializerOptions Options = new()
    {
        WriteIndented = true,
        NewLine = "\n",
        Encoder = JavaScriptEncoder.UnsafeRelaxedJsonEscaping,
    };

    /// <summary>The environment variables that are for the compiler's own tests and that no customer page names, each stated by a design
    /// document: the statement bound of a divided body (docs/CONTROL_FLOW_DESIGN.md).</summary>
    private static readonly IReadOnlySet<string> InternalVariables = new HashSet<string>(StringComparer.Ordinal) { BodyDivision.BoundVariable };

    private static JsonArray Strings(IEnumerable<string> values) =>
        new([.. values.Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal).Select(v => (JsonNode?)JsonValue.Create(v))]);

    /// <summary>The long names of the options <paramref name="commands"/> take that the help shows.</summary>
    private static HashSet<string> LongOptions(IEnumerable<Command> commands) =>
        [.. commands.SelectMany(c => c.Options.Where(o => !o.Hidden)).SelectMany(o => o.Aliases.Append(o.Name))
            .Where(n => n.StartsWith("--", StringComparison.Ordinal))];

    /// <summary>The options of a compile as the command-line reference lists them, in the order `--help` prints them: the name, the
    /// other spellings, the value's name (bracketed when the value may be left out) and the help text. The help and version
    /// options of System.CommandLine are left out: their text follows the host's UI culture.</summary>
    private static JsonArray CompileOptionRows() =>
        new([.. Program.BuildParser().Command.Options
            .Where(o => !o.Hidden && o is not System.CommandLine.Help.HelpOption && o is not VersionOption)
            .Select(o => (JsonNode?)new JsonObject
            {
                ["name"] = o.Name,
                ["aliases"] = new JsonArray([.. o.Aliases.Order(StringComparer.Ordinal).Select(a => (JsonNode?)JsonValue.Create(a))]),
                ["value"] = o.HelpName is not { } help ? "" : o.Arity.MinimumNumberOfValues == 0 ? $"[{help}]" : $"<{help}>",
                ["help"] = o.Description,
            })]);

    /// <summary>Every environment variable the product reads: the runtime's registry, and every constant of a product assembly that
    /// names one, so a variable the compiler gains is here with no list to extend.</summary>
    private static IEnumerable<string> EnvironmentVariables() =>
        new[] { typeof(Program), typeof(BodyDivision), typeof(OperandPositions), typeof(FrontendDescriptors), typeof(EditionInfo), typeof(RunUnit),
                typeof(WiseOwl.Cobol.Backend.CSharp.RoslynBackend), typeof(WiseOwl.Cobol.Backend.Cil.Srm.SrmBackend), typeof(WiseOwl.Cobol.Backend.Cil.Cecil.CecilBackend),
                typeof(WiseOwl.Cobol.Listing.ListingRequest) }
            .Select(t => t.Assembly).Distinct()
            .SelectMany(a => a.GetTypes())
            .SelectMany(t => t.GetFields(BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static | BindingFlags.DeclaredOnly))
            .Where(f => f.IsLiteral && f.FieldType == typeof(string))
            .Select(f => (string?)f.GetRawConstantValue())
            .OfType<string>()
            .Where(v => Regex.IsMatch(v, "^WISEOWL_COBOL_[A-Z_]+$"))
            .Concat(RuntimeConfig.All.Select(e => e.Name))
            .Except(InternalVariables);

    /// <summary>The elements a kind's Annex A.1 row names: a name by itself, a numbered family by its first and last.</summary>
    private static IEnumerable<string> ImplementorNameElements(SystemNameKind kind) =>
        ImplementorNames.All.Values.Where(r => r.Kind == kind)
            .GroupBy(r => Regex.Replace(r.Name, "[0-9]+$", ""))
            .Select(g => g.OrderBy(r => r.Name.Length).ThenBy(r => r.Name, StringComparer.Ordinal).ToList())
            .SelectMany(family => family.Count == 1 ? [family[0].Name] : new[] { family[0].Name, family[^1].Name });

    private static JsonObject Facts()
    {
        var level3 = ExceptionCatalog.Level3Rows;
        var sortMembers = typeof(CobolSort).GetMethods(BindingFlags.Public | BindingFlags.Static)
            .Select(m => new JsonObject
            {
                ["name"] = m.Name,
                ["parameters"] = new JsonArray([.. m.GetParameters().Select(p => (JsonNode?)new JsonObject { ["name"] = p.Name, ["optional"] = p.IsOptional })]),
            })
            .OrderBy(o => o.ToJsonString(), StringComparer.Ordinal);
        var compile = LongOptions([Program.BuildParser().Command]);
        var verbs = LongOptions([DiagnosticHelp.BuildParser(), .. Program.BuildCheckBatchParser().Subcommands, .. Program.BuildPointsBatchParser().Subcommands,
            .. McsCommand.BuildParser().Subcommands.SelectMany(c => c.Subcommands), .. VsCodeCommand.BuildParser().Subcommands.SelectMany(c => c.Subcommands)]);
        var codes = DiagnosticCatalog.All.Select(d => d.Code)
            .Concat(typeof(FrontendDescriptors).GetFields().Where(f => f.FieldType == typeof(FrontendDescriptor)).Select(f => ((FrontendDescriptor)f.GetValue(null)!).Code))
            .Concat(TestRepo.ConstructRows().Select(c => c.GetProperty("diagnosticCode").GetString()!));
        return new JsonObject
        {
            ["comment"] = "GENERATED by DocumentedFactsDriftTests from the compiler (WISEOWL_COBOL_WRITE_DOC_FACTS=1); read by "
                + "scripts/doc_audits.py to hold the Markdown to the compiler without a compiler test opening a Markdown file. Do not edit.",
            // The conformance statement, section 7: DOC-A.1-62 and DOC-A.1-93.
            ["dynamicLengthMaximum"] = CobolDynString.MaxLength,
            ["returnedValueMaximum"] = TextFunctions.ReturnedValueMaximum,
            // DOC-A.1-99 and DOC-A.1-100.
            ["ecImplementorLevel2Names"] = Strings(level3.Where(i => i.Fatality == EcFatality.Imp).Select(i => i.Name)),
            ["ecImpSuffixNames"] = Strings(level3.Where(i => i.Name.StartsWith("EC-IMP-", StringComparison.Ordinal)).Select(i => i.Name)),
            // DOC-A.1-92.
            ["functionDeviceFormRowNames"] = Strings(Enum.GetValues<IntrinsicFunction>()
                .Where(f => IntrinsicCatalog.Of(f).DeviceForm != FunctionDeviceForm.Value).Select(IntrinsicFunctionNames.NameOf)),
            // docs/VERSION_CHANGE_REFERENCE.md's behavior anchors, and the edition each behavior changed in (scripts/spec/lineage_screen.py).
            ["dialectBehaviors"] = new JsonArray([.. DialectBehaviors.All.ToArray().OrderBy(r => r.Id, StringComparer.Ordinal)
                .Select(r => (JsonNode?)new JsonObject { ["id"] = r.Id, ["vcrRow"] = r.VcrRow, ["changedIn"] = r.ChangedIn })]),
            // Section 3.2.
            ["relaxedRules"] = Strings(RelaxedRules.All.Select(RelaxedRuleRegisterDriftTests.DocumentedRow)),
            ["nonstandardExtensionIds"] = Strings(NonstandardExtensionRegister.Entries.Select(e => e.Id)),
            // DOC-A.1-189, DOC-A.1-190 and DOC-A.1-191.
            ["implementorNameElements"] = new JsonObject([.. Enum.GetValues<SystemNameKind>()
                .Select(kind => KeyValuePair.Create(kind.ToString(), (JsonNode?)Strings(ImplementorNameElements(kind))))]),
            // The manual: the diagnostic codes a page may name; the options of a compile and those only another verb takes; the exit
            // statuses; the environment variables.
            ["allocatedDiagnosticCodes"] = Strings(codes),
            ["cliOptions"] = Strings(compile),
            ["cliVerbOptions"] = Strings(verbs.Except(compile)),
            // docs/manual/reference/command-line.md (scripts/docs/ref_compiler.py).
            ["cliOptionReference"] = CompileOptionRows(),
            ["cliExitStatuses"] = new JsonArray([.. Program.ExitStatuses.Select(s => (JsonNode?)JsonValue.Create(s))]),
            ["environmentVariables"] = Strings(EnvironmentVariables()),
            // docs/manual/reference/exception-conditions.md (scripts/docs/ref_runtime.py).
            ["exceptionConditions"] = new JsonArray([.. level3.OrderBy(i => i.Name, StringComparer.Ordinal).Select(i => (JsonNode?)new JsonObject
            {
                ["name"] = i.Name,
                ["fatal"] = i.IsFatal,
                ["introducedIn"] = i.IntroducedIn,
                ["raisedBy"] = StatementRaiseDeclarations.AllDeclaredNames.Contains(i.Name) ? "statement"
                    : UndetectedExceptionConditionTests.RaisedAtTheActivationBoundary.Contains(i.Name) ? "activation" : "none",
            })]),
            // The design documents' CobolSort calls and the binder design's OperandPositions table.
            ["cobolSortMembers"] = new JsonArray([.. sortMembers]),
            ["operandPositionRows"] = Strings(typeof(OperandPositions).GetFields(BindingFlags.Public | BindingFlags.Static)
                .Where(f => f.FieldType == typeof(OperandPosition)).Select(f => f.Name)),
        };
    }

    [Fact]
    public void TheFactsFile_IsWhatTheCompilerReports()
    {
        string path = TestRepo.At("tests", "doc-facts", "compiler-facts.json");
        string rendered = Facts().ToJsonString(Options) + "\n";
        if (Environment.GetEnvironmentVariable(DiagnosticReferenceFactsTests.WriteVariable) == "1")
        {
            File.WriteAllText(path, rendered);
            return;
        }
        Assert.True(File.ReadAllText(path).Replace("\r\n", "\n") == rendered,
            "tests/doc-facts/compiler-facts.json is out of step with the compiler: a documented fact moved. Regenerate it "
            + $"({DiagnosticReferenceFactsTests.WriteVariable}=1 dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter "
            + "\"FullyQualifiedName~DocumentedFactsDriftTests\"), then run `python scripts/doc_audits.py --check` and correct the document that states the fact.");
    }

    /// <summary>The status the parser gives a command line it refuses is the one the manual's table prints
    /// (<see cref="Program.UsageErrorExitCode"/>): it is the parser library's own, so it is measured.</summary>
    [Theory]
    [InlineData("a.cob --no-such-option")]
    [InlineData("a.cob --backend foo")]
    [InlineData("a.cob --std 1985")]
    [InlineData("")]
    public void ARefusedCommandLine_ExitsWithTheUsageStatus(string commandLine)
    {
        using var output = new StringWriter();
        var quiet = new InvocationConfiguration { EnableDefaultExceptionHandler = false, Output = output, Error = output };
        string[] args = commandLine.Split(' ', StringSplitOptions.RemoveEmptyEntries);
        Assert.Equal(Program.UsageErrorExitCode, Program.Parse(args).Invoke(quiet));
    }
}
