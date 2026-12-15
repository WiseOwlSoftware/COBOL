// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE HAND THROW ARMS CAN ONLY FALL (DESIGN-architecture-review §8.5 "The ratchet"). A switch over a <c>closed</c>
/// hierarchy that names every case is exhaustive, and a forgotten case is CS8509, an error under <c>TreatWarningsAsErrors</c>; a
/// <c>_ =&gt; throw</c> or <c>default: throw</c> arm beside it turns that compile error back into a run-time throw. No such arm remains where
/// the compiler proves it dead (the code builds with the arm gone), and the compiler's and front end's abstract hierarchies
/// whose cases are all in their assembly are closed. The arms that remain are over a partial function (a switch that covers some cases of a root on
/// purpose), an enum (whose unnamed values a switch cannot exclude) or another open domain. This test counts them per file, a discard
/// arm whose expression is a <c>throw</c> and a <c>default:</c> section whose first statement is one, and fails when a file's count
/// rises above its pin: a new consumer of a closed root names its cases. A count below its pin is reported too, so the pin follows the
/// count down.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ThrowArmRatchetDriftTests
{
    /// <summary>The pins. A file absent here is pinned at zero.</summary>
    private static readonly Dictionary<string, int> Pins = new(StringComparer.Ordinal)
    {
        ["WiseOwl.Cobol.Compiler/Backend/CodeGenBackend.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Bound/BoundAccept.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Bound/BoundExceptionSelector.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Bound/IntrinsicCarrierRules.cs"] = 1,
        // MoveClassifier.CanClassify, a switch over the MoveKind enum whose unnamed values its discard arm refuses (kb/Work PB6861).
        ["WiseOwl.Cobol.Compiler/Binding/Bound/MoveClassifier.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Bound/NumericLanes.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/ConfigurationStep.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/ConstantOperandEvaluator.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/DataBinder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/EcRaiseSite.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/EditionContext.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/FactSetKind.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/FileControlBinder.IoControl.cs"] = 13,
        ["WiseOwl.Cobol.Compiler/Binding/FileDescriptionFormats.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Binding/ImplementorNameRegistry.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Binding/IntrinsicArgumentRules.TypeSix.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/IntrinsicArgumentRules.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Binding/Repository/ImportedOoSymbols.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Model/ActivationCrossing.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Model/Carrier.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Model/HostSurface.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Model/ItemCategory.cs"] = 1,
        // The ArithmeticMode tables, each a switch over an enum whose unnamed values its discard arm refuses; NumvalFCapacityExponent
        // is one of them.
        ["WiseOwl.Cobol.Compiler/Binding/Model/OptionsModel.cs"] = 7,
        ["WiseOwl.Cobol.Compiler/Binding/Model/PicInfo.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Model/PlaceBuilder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Model/StrongTypeModel.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Binding/Model/UsagePhrase.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/NameResolution.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/NameTables/DeclarationFact.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Binding/NameTables/DeclarationRefusals.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/NameTables/SymbolTable.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/NameTables/TypeNames.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/OoDefinitionRules.cs"] = 3,
        ["WiseOwl.Cobol.Compiler/Binding/Passes/ResolveRedefinesPass.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/ArgumentOrder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/ExceptionPhraseRequirement.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/ExpressionBinder.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/OpenModeOperand.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/AddressIdentifierBinder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/OmittedArgumentBinder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/IntrinsicBinder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/OoBinder.OoIdentifier.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ParameterConformance.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/ValidateBinder.cs"] = 1,   // partial function: ClassTestOn retargets the three class-test nodes ValidateBinder.ClassTest binds, never another condition
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/SetPointerBinder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/StrongGroupComparison.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/RefResolution.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/ReferenceResolver.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/ReportEntryClauseTable.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/ReportGroupResolution.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/ReportModel.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Binding/ReportSectionBinder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Repository/ExpansionPlacementPass.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/Repository/RepositoryVocabulary.cs"] = 19,
        ["WiseOwl.Cobol.Compiler/Binding/SourceUnitShape.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Binding/SymbolTableFinish.cs"] = 3,
        ["WiseOwl.Cobol.Compiler/Binding/Validation/RecordAreaRule.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Binding/Validation/StatementValidation.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/DataDivision/GroupImageCodec.cs"] = 4,
        ["WiseOwl.Cobol.Lowering/ActivationDescriptionTree.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/DataDivision/SeedNodes.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Emit/CSharpOperators.cs"] = 2,   // the C# spelling of a RelationalOperator and of a LogicalOperator: a switch over an open enum, a partial function over its named members
        ["WiseOwl.Cobol.Lowering/Emit/CSharpTypes.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Emit/IntrinsicRenderer.cs"] = 4,
        ["WiseOwl.Cobol.Lowering/Emit/NumericRenderer.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Emit/OperandText.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/ExceptionSelectionEmitter.cs"] = 2,
        ["WiseOwl.Cobol.Lowering/HostEntryEmitter.cs"] = 3,   // partial functions: NumericDecode's node twin of its text arm (the text arm goes with Call), and Land over the host value's tree type (PB6912)
        ["WiseOwl.Cobol.Lowering/ProgramClassEmitter.cs"] = 1,   // partial function: a GLOBAL bridge's by-reference type over the open CallBridgeKind (a presence and a cell are aliased by value), PB6902
        ["WiseOwl.Cobol.Lowering/PublishedRecordEmitter.cs"] = 3,   // partial function: a host type kind the published record holds no member of (PB6912)
        ["WiseOwl.Cobol.Lowering/RepositoryAttributeNodes.cs"] = 1,   // partial function: an attribute argument value is an object; a value the schema cannot hold is refused, as RepositoryAttributeRenderer's twin arm (PB6912)
        ["WiseOwl.Cobol.Lowering/RepositoryAttributeRenderer.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Roslyn/ConstantEvaluator.cs"] = 2,   // partial functions: the default arm declines the fold (FoldDeclined), PB6898
        ["WiseOwl.Cobol.Lowering/Roslyn/ConstantExpression.cs"] = 1,   // partial function: an unknown escape declines the fold, PB6898
        ["WiseOwl.Cobol.Lowering/Roslyn/LocalNames.cs"] = 2,
        ["WiseOwl.Cobol.Lowering/Roslyn/ObjectComputerEmit.cs"] = 1,
        // PlaceTree: Read and Write over the open Place (a place kind with no tree refuses by name), and the PositionOperator enum (a partial function over an enum);
        // the group channel's GroupImage, WriteGroupImage, GroupLeaves and WriteGroupLeaves, each a partial function over the open Place for the same reason (kb/Work PB6873),
        // and SendingGroupValue's bit and national arms, the same partial function (kb/Work PB6894, PB6895), WriteGroupValue, its receiving twin (kb/Work PB6874, PB6894),
        // and CurrentImage over the open Place a variable-length group's composition names (a struct place builds; kb/Work PB6895), and StorageImage over an elementary
        // item's PICTURE, StorageImage.Of's partial function (an item with no storage image is the Tier-C island; kb/Work PB6999), and NumericImage and CarrierOfNumericImage,
        // each a partial function over the open EmitType of a numeric item's read (the CobolNum.FormatImage / StoreImage overload; kb/Work PB6878).
        ["WiseOwl.Cobol.Lowering/Roslyn/PlaceTree.cs"] = 14,
        ["WiseOwl.Cobol.Lowering/Tree/StorageEmitTypes.cs"] = 1,
        ["WiseOwl.Cobol.Backend.CSharp/Printing/CSharpExprPrinter.cs"] = 2,
        ["WiseOwl.Cobol.Backend.CSharp/Printing/CSharpStmtPrinter.cs"] = 1,
        ["WiseOwl.Cobol.Backend.CSharp/Printing/CSharpTypeText.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Roslyn/PlaceRenderer.cs"] = 3,
        ["WiseOwl.Cobol.Lowering/Roslyn/PositionRenderer.cs"] = 2,
        ["WiseOwl.Cobol.Lowering/Roslyn/RuntimeApi.cs"] = 10,
        ["WiseOwl.Cobol.Backend.CSharp/RoslynBackend.cs"] = 1,
        // The C# printer's arms (kb/Work PB6863), each over an open domain: an AddressOf's EmitRefKind (an enum, whose by-value member is no address) and a constant's
        // boxed value (an object; the checker's ConstantProblem bounds it, and the printer names a type it cannot spell yet); the statements that are one line (a partial
        // function over EmitStmt: a block statement cannot stand in text); EmitType, an abstract record that is not closed; and a BinaryOp outside the operators C# spells (the enum also holds checked and logical forms the printer refuses).
        ["WiseOwl.Cobol.Backend.CSharp/Printing/CSharpExprPrinter.cs"] = 3,
        ["WiseOwl.Cobol.Backend.CSharp/Printing/CSharpStmtPrinter.cs"] = 1,
        ["WiseOwl.Cobol.Backend.CSharp/Printing/CSharpTypeText.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/StatementEmitter.cs"] = 3,
        ["WiseOwl.Cobol.Lowering/Verbs/CallEmitter.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Verbs/CommunicationEmitter.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Verbs/CorrespondingEmitter.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Verbs/ElementaryMoveConverter.cs"] = 1,   // CharacterStore, a switch over the PicCategory enum whose unnamed values its default section refuses
        // OpenCloseEmitter.EmitCloseStatement: the runtime CLOSE entry of a BoundCloseKind, a switch over an enum whose unnamed values its discard arm refuses
        ["WiseOwl.Cobol.Lowering/Verbs/OpenCloseEmitter.cs"] = 1,
        // the C# spelling of a TypeDeclKind and of a Visibility: a switch expression over an open enum, a partial function over its named members (kb/Work PB6879)
        ["WiseOwl.Cobol.Backend.CSharp/Printing/CSharpDeclPrinter.cs"] = 2,
        ["WiseOwl.Cobol.Lowering/Verbs/SequentialIoEmitter.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Verbs/SetEmitter.cs"] = 1,
        ["WiseOwl.Cobol.Lowering/Verbs/SortEmitter.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/CompilerDriver.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Listing/CrossReferenceBuilder.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Listing/DataMapBuilder.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Listing/DiagnosticSectionBuilder.cs"] = 2,
        ["WiseOwl.Cobol.Compiler/Listing/DirectiveEffectsBuilder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Listing/IlDisassembler.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Listing/ListingBuilder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Listing/ObjectCodeMapReader.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Listing/ProgramRangeBuilder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Listing/SourceSectionBuilder.cs"] = 1,
        ["WiseOwl.Cobol.Compiler/Listing/SyntaxSpanBuilder.cs"] = 1,
        ["WiseOwl.Cobol.Frontend/Common/CompilerDirectiveWords.cs"] = 1,
        ["WiseOwl.Cobol.Frontend/Common/RelationalOperator.cs"] = 1,   // Negated over the open RelationalOperator enum, a partial function over its named members
        ["WiseOwl.Cobol.Frontend/Diagnostics/Diagnostic.cs"] = 1,
        ["WiseOwl.Cobol.Frontend/Expressions/CompileTimeArithmetic.cs"] = 3,
        ["WiseOwl.Cobol.Frontend/Expressions/CompileTimeExpressionEvaluator.cs"] = 1,
        // ANTLR's own `default: throw new NoViableAltException(this)` arm of every LL(1) decision: the generated parser is a
        // partial function over the token stream by construction. The decisions that read a cobolWord first
        // are LL(1) switches, each with its arm, not adaptive predictions (whose dead end AdaptivePredict throws, no arm).
        ["WiseOwl.Cobol.Frontend/Generated/CobolParserCore.cs"] = 161,
        ["WiseOwl.Cobol.Frontend/Parsing/ConditionalPhrases.cs"] = 1,
        ["WiseOwl.Cobol.Frontend/Preprocessor/FlagDirective.cs"] = 4,
    };

    private static Dictionary<string, int> Census()
    {
        Dictionary<string, int> counts = new(StringComparer.Ordinal);
        foreach (string project in new[] { "WiseOwl.Cobol.Compiler", "WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Backend.CSharp", "WiseOwl.Cobol.Frontend" })
        {
            string dir = TestRepo.Src(project);
            foreach (string file in Directory.GetFiles(dir, "*.cs", SearchOption.AllDirectories).Order(StringComparer.Ordinal))
            {
                string relative = Path.GetRelativePath(TestRepo.Src(), file).Replace('\\', '/');
                if (relative.Contains("/obj/", StringComparison.Ordinal) || relative.Contains("/bin/", StringComparison.Ordinal)) continue;
                var root = CSharpSyntaxTree.ParseText(File.ReadAllText(file)).GetRoot();
                int arms = root.DescendantNodes().OfType<SwitchExpressionArmSyntax>()
                    .Count(a => a.Pattern is DiscardPatternSyntax && a.WhenClause is null && a.Expression is ThrowExpressionSyntax);
                int sections = root.DescendantNodes().OfType<SwitchSectionSyntax>()
                    .Count(s => s.Labels.Any(l => l is DefaultSwitchLabelSyntax) && s.Statements.FirstOrDefault() is ThrowStatementSyntax);
                if (arms + sections > 0) counts[relative] = arms + sections;
            }
        }
        return counts;
    }

    [Fact]
    public void HandThrowArms_NeverRise_AndThePinsFollowThemDown()
    {
        var counts = Census();
        Assert.True(counts.Count > 0, "The census found no throw arm under the compiler, its C# back end or the front end: the sweep's directories moved, and this test no longer measures anything.");
        var risen = counts.Where(c => c.Value > Pins.GetValueOrDefault(c.Key)).Select(c => $"{c.Key}: {c.Value} (pin {Pins.GetValueOrDefault(c.Key)})").ToList();
        var fallen = Pins.Where(p => counts.GetValueOrDefault(p.Key) < p.Value).Select(p => $"{p.Key}: {counts.GetValueOrDefault(p.Key)} (pin {p.Value})").ToList();
        Assert.True(risen.Count == 0, "A new hand throw arm (kb/Work PB6169): over a closed root, name every case and let CS8509 guard the switch; over "
            + "a partial function, say so in a comment and raise the pin in the same change:\n  " + string.Join("\n  ", risen) + Listing(counts));
        Assert.True(fallen.Count == 0, "A file's hand throw arms fell below its pin: lower the pin to the count, so the ratchet holds it there:\n  "
            + string.Join("\n  ", fallen) + Listing(counts));
    }

    private static string Listing(Dictionary<string, int> counts) =>
        "\nThe census, as pins:\n" + string.Join("\n", counts.Select(c => $"        [\"{c.Key}\"] = {c.Value},"));
}
