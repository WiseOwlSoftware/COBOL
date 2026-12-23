// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ THE C# PRINTER'S TABLE OF CALL PRESENTATION, KEYED BY MEMBER IDENTITY (kb/Work PB6838, PB6863; DESIGN-emit-tree.md section 2.3). The tree states a call by its exact
/// <see cref="MethodTarget"/> and positional arguments; whether the C# prints its method type arguments, names an argument or leaves a defaulted one out is the printer's, and it
/// comes from here, never from a flag on the node. Today every call prints its type arguments when the target is a <see cref="MethodInstance"/>, and every argument positionally
/// but the options <see cref="NamedArguments"/> names; a family whose text infers the arguments (<c>Array.ConvertAll</c>, <c>Enumerable.Select</c> and <c>ToArray</c>) or names
/// one adds its member here with the package that builds the call.
/// </summary>
internal static class CallStyle
{
    /// <summary>Whether the call's method type arguments are written (<c>Method&lt;T&gt;(…)</c>) rather than left to inference.</summary>
    public static bool PrintsTypeArguments(MethodTarget target) => target is MethodInstance && !Infers(target.Definition);

    /// <summary>Whether a lambda argument of the call is written with implicit parameter types (<c>__e =&gt; …</c>): a call of <c>Array.ConvertAll</c>, whose type arguments the lambda's
    /// parameter and result give (see <see cref="Infers"/>).</summary>
    public static bool InfersLambdaParameters(MethodRef method) =>
        method.DeclaringType is RuntimeType { Type: { Namespace: "System", Name: "Array" } } && method.Name == "ConvertAll"
        || method.DeclaringType is GenericInstance { Definition: RuntimeType { Type: { Namespace: "WiseOwl.Cobol.Runtime", Name: "CobolDynTable`1" } } }
            && method.Name is "CurrentOccurrencesAs" or "Recreated" or "Recreate" or "CreatedAs" or "CurrentImage"
        || method.DeclaringType is RuntimeType { Type: { Namespace: "WiseOwl.Cobol.Runtime", Name: "CobolVarGroup" } }
            && method.Name is "StoreTableComponent" or "StoreGroupTableComponent"
        || method.DeclaringType is RuntimeType { Type: { Namespace: "WiseOwl.Cobol.Runtime", Name: "CobolTable" } }
            && method.Name is "ConcatImages" or "ConcatVarImages"
        // a table(ALL) argument list evaluated once for its leading argument, IntrinsicArguments.With(list, __w => …) (IntrinsicRenderer.LeadThenTail)
        || method.DeclaringType is RuntimeType { Type: { Namespace: "WiseOwl.Cobol.Runtime", Name: "IntrinsicArguments" } } && method.Name == "With"
        // a table SORT gathers an element's managed slots, and a table's leaf vector its occurrences (PlaceTree.CellLeaves), with Enumerable.Select(Enumerable.Range(…), __k => …):
        // an inferred lambda's method carries no nullable context
        || method.DeclaringType is RuntimeType { Type: { Namespace: "System.Linq", Name: "Enumerable" } } && method.Name == "Select";

    /// <summary>The optional parameters a call of <paramref name="method"/> passes BY NAME, in the order its C# writes them, or empty for a call that passes every argument by
    /// position. A named argument at its default (a constant equal to it) is left out. The order is IL, not style: C# evaluates named arguments in the order written, and when that
    /// order is not the parameters' order Roslyn spills each non-constant argument to a temporary before the call (kb/Work PB6902 review round 1: printing
    /// <c>ProgramRegistry.Register</c> positionally moved the <c>formals</c> array and the <c>returning</c> item out of their temporaries, 190 oracle cases of changed IL). So
    /// the registrar's call names its options as every module was compiled with them: <c>staticReset</c>, the count facts and checking bit, <c>returning</c> and <c>formals</c>
    /// before <c>isFunction</c> and <c>externalizedName</c>, though the runtime declares those two first.</summary>
    public static ImmutableArray<string> NamedArguments(MethodRef method) =>
        method.DeclaringType is RuntimeType { Type: { Namespace: "WiseOwl.Cobol.Runtime", Name: "ProgramRegistry" } } && method.Name == "Register" ? RegisterOptions : [];

    /// <summary>The optional parameters a construction of <paramref name="ctor"/> passes BY NAME, in the order its C# writes them (<see cref="NamedArguments(MethodRef)"/>'s rule),
    /// or empty. A CALL argument's sending operand (<c>MoveSending</c>, §2023:14.2.3 GR9) names its options after the characters in the order every module was compiled with
    /// them: an option past <c>Unscaled</c> or <c>Real</c> left at its default is evaluated before the defaults C# fills in, which Roslyn spills to a temporary.</summary>
    public static ImmutableArray<string> NamedArguments(CtorRef ctor) =>
        ctor.DeclaringType is RuntimeType { Type: { Namespace: "WiseOwl.Cobol.Runtime", Name: "MoveSending" } } ? MoveSendingOptions : [];

    private static readonly ImmutableArray<string> MoveSendingOptions =
        ["StorageImage", "Group", "Fill", "Numeric", "Unscaled", "Scale", "Real", "Approximate", "Computed", "NationalGroup", "DeEdit"];

    private static readonly ImmutableArray<string> RegisterOptions =
        ["staticReset", "formalCount", "requiredCount", "argMismatchChecking", "returning", "formals", "isFunction", "externalizedName"];

    /// <summary>The generic members whose C# call leaves the type argument to inference, by member identity (declaring type and member name): every emitter wrote the table accessor
    /// <c>CobolTable.At</c> and the omitted-formal guards <c>OmittedFormal.Ref</c> and <c>OmittedFormal.Carrier</c> without one (<c>CobolTable.At(table, i)</c>), since the argument is the
    /// table's own element type, and <c>Enumerable.ToArray</c> takes its sequence's. Every other generic member (<c>IntrinsicArguments.AllArgs</c>, <c>Fill</c>, <c>ArgConcat</c>) was written with its <c>&lt;T&gt;</c>, so it prints it.</summary>
    private static bool Infers(MethodRef method) =>
        method.DeclaringType is RuntimeType { Type: { Namespace: "WiseOwl.Cobol.Runtime" } type }
            && (type.Name, method.Name) is ("CobolTable", "At") or ("OmittedFormal", "Ref") or ("OmittedFormal", "Carrier")
        // the array of a sequence takes the sequence's element type (Enumerable.ToArray(Enumerable.Select(…)))
        || method.DeclaringType is RuntimeType { Type: { Namespace: "System.Linq", Name: "Enumerable" } } && method.Name == "ToArray"
        // A record struct's image members convert a table with <c>Array.ConvertAll(table, __e => …)</c>: the element type is the table's own and the result type the lambda's,
        // and written out the string argument would be a non-null string of the nullable-annotated context, which the inferred one is not (a NullableAttribute on the cached delegate).
        || InfersLambdaParameters(method);
}
