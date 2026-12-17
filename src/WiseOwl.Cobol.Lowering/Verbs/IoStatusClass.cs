using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ THE ONE TABLE FROM AN I-O STATUS VALUE TO THE CONDITION IT EXPRESSES, as the C# test the emitted
/// branch reads (kb/Work PB810). Every I-O verb's phrase dispatch — AT END, INVALID KEY, the NOT phrases, the
/// END-OF-PAGE success guard, ON EXCEPTION — and both generated after-verb hooks (<c>__IoCheck</c>,
/// <c>__IoCheckEc</c>) ask one of these three questions of a status, and they ask it HERE, so no site can answer
/// it from a paraphrase. <c>IoStatusClassDriftTests</c> forbids a first-character status comparison anywhere else
/// under <c>CodeGen</c>.
/// <para><b>The table is §2023:9.1.13.1's own.</b> <i>"I-O status expresses one of the following conditions upon
/// completion of the input-output operation"</i> and §2023:9.1.13.2 through §2023:9.1.13.11 then give each condition its
/// class of values. Three of those classes drive a phrase:</para>
/// <list type="bullet">
/// <item><b>Successful completion</b> — the <c>'0x'</c> class (§2023:9.1.13.2, and §2023:9.1.13.3's implementor-defined
///   <c>'0x'</c>): the NOT AT END / NOT INVALID KEY / NOT END-OF-PAGE / NOT ON EXCEPTION imperatives.</item>
/// <item><b>At end</b> — <i>"A sequential READ statement was unsuccessfully executed as a result of an at end
///   condition"</i> (§2023:9.1.13.1), whose values are §2023:9.1.13.4's '10' and '14': the AT END imperative
///   (§2023:14.9.30.4 GR24c).</item>
/// <item><b>Invalid key</b> — §2023:9.1.13.5's <c>'2x'</c> values: the INVALID KEY imperative (§2023:9.1.14).</item>
/// </list>
/// <para>⛔ <b>EVERY OTHER UNSUCCESSFUL STATUS TAKES NO PHRASE, and that is a rule, not a default.</b> The
/// determination of kb/Work PB810: §2023:14.9.30.4 GR21 sets '46' for a sequential READ whose previous READ or START
/// was unsuccessful and says execution <i>"proceeds as indicated in General rule 24"</i>, but GR24's actions are
/// conditioned on its own first words — <i>"If, during the execution of the READ statement, the at end condition
/// exists"</i> — and '46' is not the at end condition: §2023:9.1.13.7 GR6 makes it a LOGIC ERROR, which §2023:9.1.13.1
/// defines as <i>"unsuccessfully executed as a result of an improper sequence of input-output operations"</i>.
/// The rule that therefore governs is §2023:14.9.30.4 GR13: <i>"If neither an at end nor an invalid key condition
/// occurs during the execution of a READ statement, the AT END phrase or the INVALID KEY phrase is ignored"</i>,
/// and GR13 b) sends control through §2023:9.1.12's input-output exception processing — a USE declarative, then the
/// end of the READ. The surveyed implementations agree: GnuCOBOL's generated AT END test is the EC-I-O-AT-END
/// exception code, and IBM Enterprise COBOL documents the AT END phrase for the at end condition only.</para></summary>
internal static class IoStatusClass
{
    /// <summary>Successful completion — the <c>'0x'</c> class (§2023:9.1.13.2 / §2023:9.1.13.3).</summary>
    public static string Successful(string status) => $"{status}[0] == '{SuccessfulClass}'";

    /// <summary>The first character of every successful status (the <c>'0x'</c> class).</summary>
    private const char SuccessfulClass = '0';

    /// <summary>The first character of every at end status (§2023:9.1.13.4's '10' and '14').</summary>
    private const char AtEndClass = '1';

    /// <summary>The first character of every invalid key status (§2023:9.1.13.5's <c>'2x'</c>).</summary>
    private const char InvalidKeyClass = '2';

    /// <summary>⛔ <see cref="Successful"/> AS EMIT-TREE NODES (kb/Work PB6906, the program shell's <c>__IoCheck</c>): <c>status[0] == '0'</c> of the string <paramref name="status"/>.</summary>
    public static EmitExpr Successful(EmitBuilder b, EmitExpr status) => FirstIs(b, status, SuccessfulClass);

    /// <summary><see cref="AtEnd"/> as emit-tree nodes.</summary>
    public static EmitExpr AtEnd(EmitBuilder b, EmitExpr status) => FirstIs(b, status, AtEndClass);

    /// <summary><see cref="InvalidKey"/> as emit-tree nodes.</summary>
    public static EmitExpr InvalidKey(EmitBuilder b, EmitExpr status) => FirstIs(b, status, InvalidKeyClass);

    /// <summary>The node twin of <see cref="Fatal(string)"/>: <c>ExceptionCatalog.IsFatalIoStatus(status)</c> (kb/Work PB6908, the EC-I-O hook).</summary>
    public static EmitExpr Fatal(EmitBuilder b, EmitExpr status) => b.Call(RuntimeRefs.ExceptionCatalog.IsFatalIoStatus, null, status);

    /// <summary><see cref="Unsuccessful(string)"/> as emit-tree nodes: the status's first character is not <c>'0'</c>.</summary>
    public static EmitExpr Unsuccessful(EmitBuilder b, EmitExpr status) =>
        b.Binary(BinaryOp.NotEqual, b.Call(RuntimeRefs.String.get_Chars, status, b.Constant(new PrimitiveType(Primitive.Int32), 0)), b.Constant(new PrimitiveType(Primitive.Char), SuccessfulClass));

    /// <summary><see cref="Warning(string)"/> as emit-tree nodes: successful (<c>status[0] == '0'</c>) and not <c>"00"</c>.</summary>
    public static EmitExpr Warning(EmitBuilder b, Func<EmitExpr> status) =>
        b.Logical(LogicalOp.AndAlso, Successful(b, status()), b.Call(RuntimeRefs.String.op_Inequality, null, status(), b.Constant(new PrimitiveType(Primitive.String), "00")));

    /// <summary><see cref="WriteBoundary(string)"/> as emit-tree nodes: the status is <c>"24"</c> or <c>"34"</c>.</summary>
    public static EmitExpr WriteBoundary(EmitBuilder b, Func<EmitExpr> status) =>
        b.Logical(LogicalOp.OrElse, b.Call(RuntimeRefs.String.op_Equality, null, status(), b.Constant(new PrimitiveType(Primitive.String), "24")),
            b.Call(RuntimeRefs.String.op_Equality, null, status(), b.Constant(new PrimitiveType(Primitive.String), "34")));

    /// <summary>The class test: the status's first character (<c>string</c>'s indexer) is <paramref name="first"/>.</summary>
    private static EmitExpr FirstIs(EmitBuilder b, EmitExpr status, char first) =>
        b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Chars, status, b.Constant(new PrimitiveType(Primitive.Int32), 0)), b.Constant(new PrimitiveType(Primitive.Char), first));

    /// <summary>Successful completion with a status that is NOT <c>'00'</c> — §2023:9.1.13.1: <i>"The exception-name for
    /// successful completion with an I-O status value that is not '00' is EC-I-O-WARNING"</i>. The one test that
    /// decides whether a successful as-if READ or WRITE of a SORT/MERGE transfer owes its EC hook.</summary>
    public static string Warning(string status) => $"({status}[0] == '0' && {status} != \"00\")";

    /// <summary>Any unsuccessful completion — every class but <c>'0x'</c> (the ON EXCEPTION arm).</summary>
    public static string Unsuccessful(string status) => $"{status}[0] != '0'";

    /// <summary>The at end condition — §2023:9.1.13.4's '10' and '14'.</summary>
    public static string AtEnd(string status) => $"{status}[0] == '{AtEndClass}'";

    /// <summary>The invalid key condition — §2023:9.1.13.5's <c>'2x'</c> values.</summary>
    public static string InvalidKey(string status) => $"{status}[0] == '{InvalidKeyClass}'";

    /// <summary>An attempt to WRITE outside the externally defined boundaries of the file — the '34' of
    /// §2023:14.9.51.4 GR20 (sequential organization: "the I-O status value of the write file connector is set to '34'") and
    /// the '24' of §2023:14.9.51.4 GR33b) (relative or indexed organization: "the I-O status associated with the write file
    /// connector is set to '24'"). The one condition SORT GR15 / MERGE GR12's implicit WRITE loop terminates on.
    /// Whole-value, not a class test: '2x' and '3x' each hold values that are not this.</summary>
    public static string WriteBoundary(string status) => $"({status} == \"24\" || {status} == \"34\")";

    /// <summary>A FATAL exception condition — §2023:9.1.13.1: "Certain classes of I-O status values indicate fatal
    /// exception conditions. These are: any that begin with the digit 3, 4, or 7, and any that begin with the digit
    /// 9 that the implementor defines as fatal." The class lives in the RUNTIME (<c>ExceptionCatalog
    /// .IsFatalIoStatus</c>, which the generated <c>__IoCheckEc</c> already asks), so this renders a call to it
    /// rather than a second copy of the digit set. §2023:9.1.13.1 makes fatality a property of the STATUS VALUE, not of
    /// exception checking — the SORT/MERGE implicit-transfer dispositions ask it with checking off.</summary>
    public static string Fatal(string status) => $"global::WiseOwl.Cobol.Runtime.Exceptions.{RuntimeApi.Access.ExceptionCatalogIsFatalIoStatus}({status})";
}
