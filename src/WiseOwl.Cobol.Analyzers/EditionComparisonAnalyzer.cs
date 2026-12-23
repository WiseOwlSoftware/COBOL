// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.Diagnostics;
using Microsoft.CodeAnalysis.Operations;

namespace WiseOwl.Cobol.Analyzers;

/// <summary>⛔ NO EDITION YEAR IS COMPARED OUTSIDE THE REGISTERS (WOCA0010; docs/rearchitecture/DESIGN-edition-rules.md section 6.5). A comparison of
/// the edition's year states a rule of one edition with no name, no text and no citation, and the next site that needs the rule writes the year again. The
/// question is asked by name instead: a construct an edition has or lacks through <c>ConstructRegistry</c>, a change in what a valid program does through
/// <c>DialectBehaviors</c>, and any other rule through a named property of <c>EditionInfo</c>, each of which states the year once beside the text it comes from.
/// <para><b>WHAT IS REFUSED.</b> A relational or equality operator, an <c>is</c> pattern, a <c>switch</c> or a <c>CompareTo</c>/<c>Equals</c> call over an
/// edition's year. A year is recognized by what it is or by what it is compared with: an <c>int</c> read from
/// <c>EditionInfo.Year</c> or from a member named <c>DialectLevel</c>; an <c>int</c> whose name says edition or dialect; or any <c>int</c> compared with
/// 2002, 2014 or 2023 (so a local of any name that holds the year is still seen), or, when the <c>int</c>'s name says year, level or edition, with 85.</para>
/// <para><b>WHERE A YEAR MAY BE COMPARED.</b> The <c>WiseOwl.Cobol.Editions</c> assembly, which holds the registers; generated trees; and, in the run time,
/// which the editions assembly references and so cannot reference it, the two types that decide there: <c>DialectBehaviors</c> and <c>IsoCitations</c>.</para></summary>
[DiagnosticAnalyzer(LanguageNames.CSharp)]
public sealed class EditionComparisonAnalyzer : DiagnosticAnalyzer
{
    /// <summary>A comparison of an edition's year outside the registers.</summary>
    public const string Id = "WOCA0010";

    /// <summary>The assembly whose types compare years: the registers of the editions.</summary>
    public const string RegisterAssembly = "WiseOwl.Cobol.Editions";

    /// <summary>The run time's two deciders, by metadata name.</summary>
    public static IReadOnlyList<string> RunTimeDeciders { get; } =
        ["WiseOwl.Cobol.Runtime.DialectBehaviors", EditionCiteAnalyzer.RunTimeDeciderName];

    private static readonly DiagnosticDescriptor Comparison = new(Id,
        "An edition's year is compared outside the edition registers",
        "This {0} compares the edition's year; ask the question by name: ConstructRegistry.IsAvailable for a construct, DialectBehaviors.IsActive for what "
        + "a valid program does, or a named property of EditionInfo (docs/rearchitecture/DESIGN-edition-rules.md section 6.5)",
        "WiseOwl.Editions", DiagnosticSeverity.Error, isEnabledByDefault: true, customTags: [WellKnownDiagnosticTags.NotConfigurable]);

    public override ImmutableArray<DiagnosticDescriptor> SupportedDiagnostics { get; } = [Comparison];

    public override void Initialize(AnalysisContext context)
    {
        context.ConfigureGeneratedCodeAnalysis(GeneratedCodeAnalysisFlags.None);
        context.EnableConcurrentExecution();
        context.RegisterCompilationStartAction(start =>
        {
            if (start.Compilation.AssemblyName == RegisterAssembly) return;
            var editionInfo = start.Compilation.GetTypeByMetadataName(EditionCiteAnalyzer.EditionInfoName);
            var deciders = RunTimeDeciders.Select(start.Compilation.GetTypeByMetadataName).OfType<INamedTypeSymbol>().ToImmutableArray();
            start.RegisterOperationAction(c =>
            {
                if (Compares(c.Operation, editionInfo) is { } kind && !IsIn(c.ContainingSymbol, deciders))
                    c.ReportDiagnostic(Diagnostic.Create(Comparison, c.Operation.Syntax.GetLocation(), kind));
            }, OperationKind.Binary, OperationKind.IsPattern, OperationKind.SwitchExpression, OperationKind.Switch, OperationKind.Invocation);
        });
    }

    /// <summary>What kind of comparison of an edition's year <paramref name="operation"/> is, or null when it is none.</summary>
    private static string? Compares(IOperation operation, INamedTypeSymbol? editionInfo) => operation switch
    {
        IBinaryOperation { OperatorKind: BinaryOperatorKind.LessThan or BinaryOperatorKind.LessThanOrEqual or BinaryOperatorKind.GreaterThan
                or BinaryOperatorKind.GreaterThanOrEqual or BinaryOperatorKind.Equals or BinaryOperatorKind.NotEquals } b
            when IsYearAgainst(b.LeftOperand, Constant(b.RightOperand), editionInfo) || IsYearAgainst(b.RightOperand, Constant(b.LeftOperand), editionInfo)
            => "operator",
        IIsPatternOperation p when MatchesYear(p.Pattern, p.Value, editionInfo) => "pattern",
        ISwitchExpressionOperation s when s.Arms.Any(a => MatchesYear(a.Pattern, s.Value, editionInfo)) => "switch expression",
        ISwitchOperation s when s.Cases.SelectMany(section => section.Clauses).Any(clause => clause switch
        {
            ISingleValueCaseClauseOperation v => IsYearAgainst(s.Value, Constant(v.Value), editionInfo),
            IPatternCaseClauseOperation p => MatchesYear(p.Pattern, s.Value, editionInfo),
            _ => false,
        }) => "switch statement",
        IInvocationOperation { TargetMethod.Name: "CompareTo" or "Equals", Instance: { } receiver, Arguments: { Length: 1 } arguments }
            when IsYearAgainst(receiver, Constant(arguments[0].Value), editionInfo) || IsYearAgainst(arguments[0].Value, Constant(receiver), editionInfo) => "call",
        _ => null,
    };

    /// <summary>Whether <paramref name="pattern"/>, matched against <paramref name="value"/> (null inside a property pattern, whose member is
    /// <paramref name="member"/>), compares a year: a constant or relational pattern anywhere in it.</summary>
    private static bool MatchesYear(IPatternOperation pattern, IOperation? value, INamedTypeSymbol? editionInfo, ISymbol? member = null)
    {
        switch (pattern)
        {
            case IConstantPatternOperation c: return IsYear(Constant(c.Value));
            case IRelationalPatternOperation r: return IsYear(Constant(r.Value));
            case INegatedPatternOperation n: return MatchesYear(n.Pattern, value, editionInfo, member);
            case IBinaryPatternOperation b:
                return MatchesYear(b.LeftPattern, value, editionInfo, member) || MatchesYear(b.RightPattern, value, editionInfo, member);
            case IRecursivePatternOperation r:
                return r.PropertySubpatterns.Any(p => MatchesYear(p.Pattern, null, editionInfo, (p.Member as IMemberReferenceOperation)?.Member))
                    || r.DeconstructionSubpatterns.Select((p, i) => (p, i))
                        .Any(x => MatchesYear(x.p, value is ITupleOperation t && x.i < t.Elements.Length ? t.Elements[x.i] : null, editionInfo));
            default: return false;
        }

        bool IsYear(object? constant) => value is not null ? IsYearAgainst(value, constant, editionInfo)
            : member is not null ? IsInt(TypeOf(member)) && IsYearNamed(member, constant, editionInfo)
            : constant is int edition && IsUnmistakable(edition);
    }

    /// <summary>Whether <paramref name="operand"/> is an edition's year in a comparison whose other side has the value <paramref name="other"/>
    /// (null when it is no constant).</summary>
    private static bool IsYearAgainst(IOperation operand, object? other, INamedTypeSymbol? editionInfo)
    {
        operand = Unwrapped(operand);
        if (operand.ConstantValue.HasValue || !IsInt(operand.Type)) return false;
        return Named(operand) is { } symbol ? IsYearNamed(symbol, other, editionInfo) : other is int edition && IsUnmistakable(edition);
    }

    private static bool IsYearNamed(ISymbol symbol, object? other, INamedTypeSymbol? editionInfo)
    {
        if (symbol.Name == "Year" && IsEditionInfo(symbol.ContainingType, editionInfo)) return true;
        if (symbol.Name == "DialectLevel" || Says(symbol, "dialect") || Says(symbol, "edition")) return true;
        return other is int edition && (IsUnmistakable(edition) || (edition == 85 && (Says(symbol, "year") || Says(symbol, "level"))));
    }

    /// <summary>An edition's year that is no other number a program of this repository compares: 85 is one (a level, a count).</summary>
    private static bool IsUnmistakable(int value) => value != 85 && EditionCiteAnalyzer.Editions.Contains(value);

    private static bool Says(ISymbol symbol, string word) =>
        symbol.Name.IndexOf(word, StringComparison.OrdinalIgnoreCase) >= 0;   // not a COBOL word: a C# identifier and an English word

    private static ITypeSymbol? TypeOf(ISymbol member) => member switch { IPropertySymbol p => p.Type, IFieldSymbol f => f.Type, _ => null };

    private static bool IsInt(ITypeSymbol? type) => type is { SpecialType: SpecialType.System_Int32 }
        || (type is INamedTypeSymbol { OriginalDefinition.SpecialType: SpecialType.System_Nullable_T } nullable
            && nullable.TypeArguments[0].SpecialType == SpecialType.System_Int32);

    private static bool IsEditionInfo(INamedTypeSymbol? type, INamedTypeSymbol? editionInfo) =>
        type is not null && editionInfo is not null && SymbolEqualityComparer.Default.Equals(type, editionInfo);

    /// <summary>The local, parameter, field, property or method <paramref name="operand"/> reads, or null for a computed value.</summary>
    private static ISymbol? Named(IOperation operand) => operand switch
    {
        ILocalReferenceOperation l => l.Local,
        IParameterReferenceOperation p => p.Parameter,
        IMemberReferenceOperation m => m.Member,
        IInvocationOperation i => i.TargetMethod,
        IConditionalAccessOperation c => Named(Unwrapped(c.WhenNotNull)),
        _ => null,
    };

    private static object? Constant(IOperation operand) => Unwrapped(operand) is { ConstantValue: { HasValue: true, Value: var value } } ? value : null;

    private static IOperation Unwrapped(IOperation operation)
    {
        while (true)
        {
            switch (operation)
            {
                case IConversionOperation c: operation = c.Operand; break;
                case IParenthesizedOperation p: operation = p.Operand; break;
                default: return operation;
            }
        }
    }

    private static bool IsIn(ISymbol? symbol, ImmutableArray<INamedTypeSymbol> types)
    {
        for (var type = symbol as INamedTypeSymbol ?? symbol?.ContainingType; type is not null; type = type.ContainingType)
            if (types.Any(t => SymbolEqualityComparer.Default.Equals(t, type.OriginalDefinition))) return true;
        return false;
    }
}
