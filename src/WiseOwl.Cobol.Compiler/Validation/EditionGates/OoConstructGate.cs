// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolOO.g4</c>: class and interface definitions, INVOKE and inline method invocation.
/// <para>A definition is recognised, not read from <c>OoClassTable</c>, which drops a duplicate or colliding definition.</para></summary>
internal sealed class OoConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.ClassDefinitionContext>(CheckClassDefinition);
        map.On<CobolParserCore.InterfaceDefinitionContext>(CheckInterfaceDefinition);
        map.On<CobolParserCore.InvokeStatementContext>(CheckInvokeStatement);
        map.On<CobolParserCore.InlineMethodInvocationContext>(CheckInlineMethodInvocation);
        map.On<CobolParserCore.InvokeArgumentContext>(CheckInvokeArgument);
    }

    /// <summary>A class definition (CLASS-ID compilation unit, ISO §2023:11.2/§2023:11.3): a COBOL-2002 introduction. The
    /// where-string embeds the class-name (<c>className(0)</c>, the
    /// class's own name, not an INHERITS base).</summary>
    private void CheckClassDefinition(CobolParserCore.ClassDefinitionContext ctx)
    {
        Check(Constructs.ClassDefinition2002,
            $"class definition '{WrittenSource.Of(ctx.classIdParagraph().className(0))}' (CLASS-ID compilation unit)");
    }

    /// <summary>An interface definition (INTERFACE-ID compilation unit, ISO §2023:11.5/§2023:11.6): a COBOL-2002
    /// introduction. The where-string embeds <c>interfaceName(0)</c> (the interface's own name).</summary>
    private void CheckInterfaceDefinition(CobolParserCore.InterfaceDefinitionContext ctx)
    {
        Check(Constructs.InterfaceDefinition2002,
            $"interface definition '{WrittenSource.Of(ctx.interfaceName(0))}' (INTERFACE-ID compilation unit)");
    }

    /// <summary>The INVOKE statement (ISO §2023:14.9.23): a COBOL-2002 introduction. <c>invokeStatement</c> is a
    /// dedicated grammar rule reached from exactly one place (<c>StatementBinder</c> → <c>OoBindInvoke</c>),
    /// so presence is the gate. A check on the bound <c>BoundInvoke</c> would get it wrong both ways:
    /// an INVOKE whose target resolves to neither a data item nor a class is refused with COBOL0823 before any
    /// node exists, and <c>BoundInvoke</c> is also the bound form of a
    /// PROPERTY get/set rewrite and of NEW / SELF-NEW, which are not INVOKE statements.</summary>
    private void CheckInvokeStatement(CobolParserCore.InvokeStatementContext ctx) =>
        Check(Constructs.Invoke2002, "the INVOKE statement");

    /// <summary>The inline method invocation (ISO §2023:8.4.3.4, the §2023:8.4.3.1.2 Format 4 identifier), gated
    /// with the rest of the object-orientation facility at 2002.
    /// <para>It is gated on recognition. The identifier(args) form has no distinctive token (ambiguous with
    /// subscripting and function-reference), so it could not yield a distinct COBOL0900 below 2023; the
    /// real construct is led by the §2023:8.7.4 invocation operator
    /// <c>::</c>, which is unambiguous with everything, so a below-2002 inline invocation names the
    /// edition instead of failing as punctuation.</para>
    /// <para>The edition edge: §2002:8.4.2.4 defines the
    /// construct ("Inline method invocation references a temporary data item returned from invocation of a
    /// method") on an operand "of class object" (§2002:8.4.2.4.2 SR2); COBOL-85's identifier is a function-identifier
    /// or a qualified, subscripted, reference-modified data-name (§1985:IV.4.3.8.5), over three classes of data,
    /// "alphabetic, numeric, and alphanumeric" (§1985:IV.4.3.3 p1); and §2002:F.2 item 82 states the change:
    /// "Support for object oriented programming has been added."</para></summary>
    private void CheckInlineMethodInvocation(CobolParserCore.InlineMethodInvocationContext ctx)
    {
        Check(Constructs.InlineMethodInvocation2002, "an inline method invocation (the '::' operator)");
    }

    /// <summary>§2023:14.9.23.2's OMITTED operand of the INVOKE statement, on the same construct row as
    /// CALL's twin. The argument's boolean operators are gated at <see cref="ExpressionConstructGate.CheckExpressionArgument"/>.</summary>
    private void CheckInvokeArgument(CobolParserCore.InvokeArgumentContext ctx)
    {
        if (ctx.OMITTED() is not null || ctx.callByReference()?.OMITTED() is not null)
            Check(Constructs.OmittedArguments2002, "the OMITTED argument");
    }
}
