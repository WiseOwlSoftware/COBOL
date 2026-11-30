// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Operations;

namespace WiseOwl.Cobol.Analyzers;

/// <summary>⛔ AN INTERPOLATION HOLE HOLDS A VALUE, NEVER A METHOD GROUP (WOCA0005; kb/Work PB6389). Since C# 10 a method group
/// with one candidate has a natural delegate type, so <c>$"... {member.OrganizationFace} ..."</c>, written where the call
/// <c>member.OrganizationFace(edition)</c> was meant, compiles to an <c>AppendFormatted</c> of a <c>Func&lt;EditionInfo, string&gt;</c>
/// and prints the delegate's type name (<c>System.Func`2[...]</c>) where the message names a fact; no compiler or stock analyzer
/// warning fires. A diagnostic that names the wrong fact does not indicate the violation (§2023:4.2.2). The rule: the value of an
/// interpolation hole, or of an operand of a string concatenation (the same splice without the braces), through any conversions, is
/// not a delegate created from a method group. A delegate a program means to print
/// is a value of its own (a local, a lambda's result), never a method group spelled where a call was meant.</summary>
[DiagnosticAnalyzer(LanguageNames.CSharp)]
public sealed class InterpolatedMethodGroupAnalyzer : DiagnosticAnalyzer
{
    /// <summary>A method group spliced into a string.</summary>
    public const string Id = "WOCA0005";

    private static readonly DiagnosticDescriptor MethodGroup = new(Id,
        "A method group spliced into a string",
        "This interpolation hole or string concatenation splices the method group '{0}', so it prints a delegate's type name; call the method (kb/Work PB6389)",
        "WiseOwl.Messages", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    public override ImmutableArray<DiagnosticDescriptor> SupportedDiagnostics { get; } = [MethodGroup];

    public override void Initialize(AnalysisContext context)
    {
        context.ConfigureGeneratedCodeAnalysis(GeneratedCodeAnalysisFlags.Analyze | GeneratedCodeAnalysisFlags.ReportDiagnostics);
        context.EnableConcurrentExecution();
        context.RegisterOperationAction(c => Report(c, ((IInterpolationOperation)c.Operation).Expression), OperationKind.Interpolation);
        // A string concatenation's operand is the same splice without the braces: `"is " + member.OrganizationFace`.
        context.RegisterOperationAction(c =>
        {
            var add = (IBinaryOperation)c.Operation;
            if (add.OperatorKind is not BinaryOperatorKind.Add || add.Type?.SpecialType is not SpecialType.System_String) return;
            Report(c, add.LeftOperand);
            Report(c, add.RightOperand);
        }, OperationKind.Binary);
    }

    /// <summary>Report <paramref name="value"/> when, through its conversions, it is a delegate created from a method group.</summary>
    private static void Report(OperationAnalysisContext context, IOperation value)
    {
        while (value is IConversionOperation conversion) value = conversion.Operand;
        if (value is IDelegateCreationOperation { Target: IMethodReferenceOperation group })
            context.ReportDiagnostic(Diagnostic.Create(MethodGroup, value.Syntax.GetLocation(), group.Method.Name));
    }
}
