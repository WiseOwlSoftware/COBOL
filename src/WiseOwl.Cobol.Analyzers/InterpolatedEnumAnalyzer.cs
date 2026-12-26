// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Operations;

namespace WiseOwl.Cobol.Analyzers;

/// <summary>A diagnostic names a COBOL construct in COBOL words, never by an enum member's name (WOCA0006).
/// An enum value spliced into a string prints the member's C# identifier: <c>$"TYPE {group.Kind}"</c> would print
/// "TYPE PageHeading" where the program wrote PAGE HEADING (or PH), a word the user never wrote and the standard does not use.
/// A diagnostic that names its construct in words the program cannot contain does not identify the violation the way §2023:4.2.2
/// asks. The rule: in the message of a diagnostic, a value of an arm, an interpolation hole or an operand of a string concatenation is not a value of
/// an enum type (through any conversions, or through the enum's own <c>ToString()</c>); the enum's owner gives it a face (a
/// method or switch that answers the COBOL words) and the message splices that.
/// <para><b>What a message is.</b> The values of an arm: each value that a <c>params</c> parameter collects for a method of a type
/// named <c>DiagnosticArm</c>, or for one that takes a parameter of that type (every report of the edition catalog). Or a string argument of an
/// invocation whose method also takes a parameter of a type named <c>DiagnosticDescriptor</c>, or of a method of a type named
/// <c>EditionContext</c> or <c>DiagnosticBag</c>. The string is followed through conditional and <c>??</c> expressions, string
/// concatenations, parentheses and interpolations to every hole that builds it, and through a local string to its initializer
/// and every assignment to it in the same body. A message a helper method returns, or a caller passes in as a parameter, is
/// beyond this rule's reach.</para></summary>
[DiagnosticAnalyzer(LanguageNames.CSharp)]
public sealed class InterpolatedEnumAnalyzer : DiagnosticAnalyzer
{
    /// <summary>An enum value spliced into a diagnostic message.</summary>
    public const string Id = "WOCA0006";

    private static readonly DiagnosticDescriptor EnumInMessage = new(Id,
        "An enum value spliced into a diagnostic message",
        "This diagnostic message splices a value of the enum '{0}', which prints the member's C# name; splice its COBOL words (kb/Work PB7470)",
        "WiseOwl.Messages", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    public override ImmutableArray<DiagnosticDescriptor> SupportedDiagnostics { get; } = [EnumInMessage];

    public override void Initialize(AnalysisContext context)
    {
        context.ConfigureGeneratedCodeAnalysis(GeneratedCodeAnalysisFlags.Analyze | GeneratedCodeAnalysisFlags.ReportDiagnostics);
        context.EnableConcurrentExecution();
        context.RegisterOperationAction(c =>
        {
            var call = (IInvocationOperation)c.Operation;
            if (TakesTheValuesOfAnArm(call.TargetMethod))
                foreach (var value in call.Arguments.SelectMany(Collected))
                    Splice(c, value, []);
            if (!ReportsADiagnostic(call.TargetMethod)) return;
            foreach (var argument in call.Arguments)
                if (argument.Parameter?.Type.SpecialType is SpecialType.System_String)
                    Walk(c, argument.Value, []);
        }, OperationKind.Invocation);
    }

    /// <summary>Whether a <c>params</c> parameter of <paramref name="method"/> collects the values of an arm.</summary>
    private static bool TakesTheValuesOfAnArm(IMethodSymbol method) =>
        method.ContainingType?.Name is "DiagnosticArm" || method.Parameters.Any(p => p.Type.Name == "DiagnosticArm");

    /// <summary>The values the call writes for a <c>params</c> parameter.</summary>
    private static IEnumerable<IOperation> Collected(IArgumentOperation argument)
    {
        if (argument.Parameter is not ({ IsParams: true } or { IsParamsCollection: true })) return [];
        IOperation value = argument.Value;
        while (value is IConversionOperation conversion) value = conversion.Operand;
        return value switch
        {
            ICollectionExpressionOperation collection => collection.Elements,
            IArrayCreationOperation { Initializer: { } written } => written.ElementValues,
            _ => [],
        };
    }

    /// <summary>Whether <paramref name="method"/> reports a diagnostic: it takes a <c>DiagnosticDescriptor</c>, or it is a member of
    /// one of the reporters that take a code.</summary>
    private static bool ReportsADiagnostic(IMethodSymbol method) =>
        method.Parameters.Any(p => p.Type.Name == "DiagnosticDescriptor")
        || method.ContainingType?.Name is "EditionContext" or "DiagnosticBag";

    /// <summary>Visit every hole and concatenation operand that builds the string <paramref name="value"/>.</summary>
    private static void Walk(OperationAnalysisContext context, IOperation value, HashSet<ILocalSymbol> followed)
    {
        while (value is IConversionOperation or IParenthesizedOperation)
            value = value is IConversionOperation conversion ? conversion.Operand : ((IParenthesizedOperation)value).Operand;
        switch (value)
        {
            case IInterpolatedStringOperation interpolated:
                foreach (var part in interpolated.Parts)
                    if (part is IInterpolationOperation hole) Splice(context, hole.Expression, followed);
                break;
            case IBinaryOperation { OperatorKind: BinaryOperatorKind.Add } add when add.Type?.SpecialType is SpecialType.System_String:
                Splice(context, add.LeftOperand, followed);
                Splice(context, add.RightOperand, followed);
                break;
            case IConditionalOperation conditional:
                Walk(context, conditional.WhenTrue, followed);
                if (conditional.WhenFalse is { } whenFalse) Walk(context, whenFalse, followed);
                break;
            case ICoalesceOperation coalesce:
                Walk(context, coalesce.Value, followed);
                Walk(context, coalesce.WhenNull, followed);
                break;
            case ILocalReferenceOperation { Local: { } local } reference when followed.Add(local):
                foreach (var source in SourcesOf(local, reference)) Walk(context, source, followed);
                break;
        }
    }

    /// <summary>The values a local string takes in its body: its initializer and the right side of every assignment to it.</summary>
    private static IEnumerable<IOperation> SourcesOf(ILocalSymbol local, IOperation reference)
    {
        IOperation root = reference;
        while (root.Parent is { } parent) root = parent;
        foreach (var op in root.Descendants())
        {
            if (op is IVariableDeclaratorOperation { Initializer.Value: { } init } declarator
                && SymbolEqualityComparer.Default.Equals(declarator.Symbol, local))
                yield return init;
            else if (op is IAssignmentOperation { Target: ILocalReferenceOperation target } assignment
                && SymbolEqualityComparer.Default.Equals(target.Local, local))
                yield return assignment.Value;   // `msg = ...` and `msg += ...` alike: the right side is spliced into the message
        }
    }

    /// <summary>Report a spliced value of an enum type; walk on into a spliced string that is itself built here.</summary>
    private static void Splice(OperationAnalysisContext context, IOperation value, HashSet<ILocalSymbol> followed)
    {
        IOperation bare = value;
        while (bare is IConversionOperation conversion) bare = conversion.Operand;
        ITypeSymbol? type = bare is IInvocationOperation { TargetMethod.Name: "ToString", Instance: { } instance, Arguments.Length: 0 }
            ? instance.Type
            : bare.Type;
        if (type is INamedTypeSymbol named && (named.TypeKind == TypeKind.Enum
            || named.OriginalDefinition.SpecialType == SpecialType.System_Nullable_T && named.TypeArguments[0].TypeKind == TypeKind.Enum))
        {
            var e = named.TypeKind == TypeKind.Enum ? named : (INamedTypeSymbol)named.TypeArguments[0];
            context.ReportDiagnostic(Diagnostic.Create(EnumInMessage, bare.Syntax.GetLocation(), e.Name));
            return;
        }
        Walk(context, bare, followed);
    }
}
