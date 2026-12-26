// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>⛔ ISO §2023:14.9.4.4 GR3d AT THE ACTIVATION BOUNDARY, AND §2023:14.2.3 GR9/GR10's LANDING THERE: the
/// argument count, each argument and the RETURNING item checked against the activated unit's registered formals, and the
/// arguments the activating element could not land itself landed through them. <see cref="ProgramTable"/>'s activation asks it
/// once the program is located, its resources are there and its recursion is admitted, before anything of the activation is
/// set up, so a refusal leaves nothing to undo.</summary>
internal static class ActivationConformance
{
    /// <summary>Check <paramref name="args"/> and <paramref name="returning"/> against <paramref name="n"/>'s registered
    /// description (a <see cref="CobolCallException"/>, EC-PROGRAM-ARG-MISMATCH, when they do not conform and checking is
    /// enabled in both elements) and answer the arguments the activation passes: <paramref name="args"/>, or a copy with the
    /// arguments landed here (<see cref="LandArguments"/>). The parameters are <see cref="ProgramTable.CallProgram"/>'s.</summary>
    public static CobolArg[] Admit(ProgramNode n, CobolArg[] args, CobolArg? returning, bool siteArgMismatchChecking,
        string[]? programSpecifiers, bool siteSizeTruncationChecking)
    {
        // §2023:14.8.2.1 via §2023:14.9.4.4 GR3d: the argument COUNT shall equal the formal
        // count except trailing OPTIONAL formals omitted. Raised ONLY "if checking for it is enabled in both
        // the activated program and activating runtime element" — the activated half is registered (the
        // unit's TURN state at its PD entry, the §2023:14.8.4.1 ExternalCheckMask precedent), the activating half
        // rides the call. Unchecked, the call proceeds LENIENTLY: a missing argument behaves as omitted, an
        // excess argument is ignored (the design doc's documented posture). The AS NESTED lane diagnoses the
        // same rule at BIND (COBOL1684) and never reaches this.
        bool mismatchChecked = siteArgMismatchChecking && n.ArgMismatchChecking;
        if (n.FormalCount >= 0 && (args.Length > n.FormalCount || args.Length < n.RequiredCount) && mismatchChecked)
            throw new CobolCallException(
                $"{Activated(n)}: {args.Length} argument(s) against {n.FormalCount} formal parameter(s) "
                + $"({n.RequiredCount} required) — ISO §2023:14.8.2.1 via {ConformanceRule(n)} — EC-PROGRAM-ARG-MISMATCH",
                "EC-PROGRAM-ARG-MISMATCH");
        // §2023:14.8.2 via §2023:14.9.4.4 GR3d: each ARGUMENT meets its FORMAL's registered description at the same
        // point, for the same reason — a violation makes "the program call … not successful", so the callee never runs
        // and never sees a window of the wrong length over the caller's storage. The activating element states each
        // argument's description (and length) and the activated unit its formals' (BoundaryItem.ArgumentViolation over
        // ArgumentConformance.CallArgumentViolation): every §2023:14.8.2 rule, with §2023:14.8.2.3.2 / §2023:14.8.2.3.3's elementary rule
        // chosen by whether the activating element has a program-specifier for THIS program — rule 2's clause identity /
        // COMPUTE / SET / MOVE when it does, rule 1's "same length" when it does not. An omitted argument (§2023:14.9.4.4 GR11)
        // has no storage to describe. Unchecked, the call proceeds LENIENTLY, as it does for the argument count above.
        // Rule 1 is "a PROGRAM for which there is no program-specifier"; rule 2 lists "a function" outright, so an
        // activated FUNCTION is always rule 2's, whatever program-specifiers the site states (a function
        // site describes its operands once its function can be compiled elsewhere, DESIGN-external-repository §4.2).
        bool specifiedProgram = n.IsFunction || (programSpecifiers is not null
            && Array.Exists(programSpecifiers, s => ExternalizedNames.Same(s, n.CallName)));
        if (mismatchChecked && n.Formals is { } formals)
            for (int i = 0; i < args.Length && i < formals.Length; i++)
                if (!args[i].Carrier.IsNull
                    && Sent(args[i]).ArgumentViolation(args[i].Mode, formals[i], specifiedProgram) is { } why)
                    throw new CobolCallException(
                        $"{Activated(n)}: argument {i + 1} ({args[i].Item.Describe()}, {args[i].Mode.ToString().ToUpperInvariant()}) "
                        + $"and the corresponding formal parameter ({formals[i].Describe()}) do not conform: {why} — "
                        + $"ISO §2023:14.8.2 via {ConformanceRule(n)} — EC-PROGRAM-ARG-MISMATCH",
                        "EC-PROGRAM-ARG-MISMATCH");
        // §2023:14.8.3.1 via §2023:14.9.4.4 GR3d: "A returning item shall be specified in the activating statement if and only if a
        // returning item is specified in the procedure division header of the activated element" (§2002:14.7.2 and §2014:14.8.2 the
        // same), asked before the two descriptions are compared. A unit registers a RETURNING item it has even when that item states
        // nothing to compare, so a null registration is a header with none. A function is always activated with a returning item
        // ("implicitly specified ... when a function ... is referenced"), and its header always has one. Unchecked, the call proceeds:
        // a result nobody receives is dropped, and a receiver nothing is delivered to keeps its content.
        if (mismatchChecked && returning is null != n.Returning is null)
            throw new CobolCallException(
                $"{Activated(n)}: "
                + (returning is null ? $"the activated {Element(n)}'s procedure division header specifies a RETURNING item and the activating statement specifies none"
                    : $"the activating statement specifies a RETURNING item and the activated {Element(n)}'s procedure division header specifies none")
                + $" — ISO §2023:14.8.3.1 via {ConformanceRule(n)} — EC-PROGRAM-ARG-MISMATCH",
                "EC-PROGRAM-ARG-MISMATCH");
        // §2023:14.8.3 via §2023:14.9.4.4 GR3d: the RETURNING items' conformance, the same check at the same
        // point — "the program call is not successful", so the callee never runs. §2023:14.8.3 does not split on the
        // program-specifier, so every lane asks the whole rule over the two descriptions (BoundaryItem.ReturningViolation
        // over ReturningConformance.CallReturningViolation), and a result a string carrier takes at the wrong length can
        // never corrupt the receiver's image. Unchecked, the call proceeds and the delivery stores into the receiver's own
        // width (CobolArgAdapt.StoreReturn).
        if (mismatchChecked && returning is { } rcv && n.Returning is { } sent && rcv.Item.ReturningViolation(sent) is { } retWhy)
            throw new CobolCallException(
                $"{Activated(n)}: the RETURNING item of the activated {Element(n)} ({sent.Describe()}) and the receiving item "
                + $"({rcv.Item.Describe()}) do not conform: {retWhy} — ISO §2023:14.8.3.3 via {ConformanceRule(n)} — EC-PROGRAM-ARG-MISMATCH",
                "EC-PROGRAM-ARG-MISMATCH");
        // §2023:14.2.3 GR9 / GR10: the records the activating element allocates "during the process of
        // initiating the activation", filled once the program is located and its arguments conform — still before GR3g's
        // transfer, so an EC-SIZE-TRUNCATION the COMPUTE raises is this CALL statement's.
        // A site that states no program-specifiers has no argument left to land here (ProgramTable.CallProgram's parameter).
        return programSpecifiers is not null && n.Formals is { } landings
            ? LandArguments(args, landings, specifiedProgram, siteSizeTruncationChecking)
            : args;
    }

    /// <summary>What <paramref name="arg"/> states of itself: an argument passed by content or by value as the sending operand it is now that it has its
    /// value (<see cref="ActivationClauses.SentAddress"/>).</summary>
    private static BoundaryItem Sent(in CobolArg arg) =>
        arg.Mode is not CobolPassMode.Reference && arg.Item is { Description: { } description } item
            ? item with { Description = ActivationClauses.SentAddress(description, arg.Carrier) } : arg.Item;

    /// <summary>What a refusal says was activated: the CALL of a program, or the function a function-identifier references.</summary>
    private static string Activated(ProgramNode n) => $"{(n.IsFunction ? "FUNCTION" : "CALL")} '{n.Name}'";

    /// <summary>The kind of element <paramref name="n"/> is, in a refusal's sentence.</summary>
    private static string Element(ProgramNode n) => n.IsFunction ? "function" : "program";

    /// <summary>The rule that applies §2023:14.8 to the activation: a CALL statement's, or a function-identifier's.</summary>
    private static string ConformanceRule(ProgramNode n) => n.IsFunction ? "§2023:8.4.3.2.3 SR13" : "§2023:14.9.4.4 GR3d";

    /// <summary>⛔ ISO §2023:14.2.3 GR9 AND GR10 AT A CALL WHOSE ACTIVATING ELEMENT DID NOT KNOW THE FORMALS. GR9
    /// splits a BY CONTENT crossing on the program reached: for "a program for which there is no program-specifier in the
    /// REPOSITORY paragraph of the activating runtime element" the argument "is moved to this allocated record without
    /// conversion" (the argument passes untouched — the formal's adapter reads its image), while for "a program for which
    /// there is a program-specifier" (<paramref name="specifiedProgram"/>) the record has the formal's description and, "if
    /// the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase" fills it. GR10 makes every BY VALUE
    /// crossing that COMPUTE whatever the program. Each such argument is landed through its formal's registered carrier
    /// (<see cref="BoundaryItem.Land"/>), the landing the activating element performs itself whenever it knows the formal,
    /// with the CALL statement's own EC-SIZE-TRUNCATION state (<paramref name="checking"/>). An omitted argument (§2023:14.9.4.4
    /// GR11) has nothing to send, and a BY REFERENCE one is GR8's shared storage. The caller's array is never written: the
    /// landed arguments are a copy, made only when one changes.
    /// <para>⛔ …EXCEPT THAT A COMPUTED VALUE HAS NOTHING TO MOVE "WITHOUT CONVERSION": a BY CONTENT argument
    /// whose <see cref="MoveSending.Computed"/> is set - a numeric function's returned value - has no representation of its own
    /// (§2023:15.4.1), so the untouched crossing the first regime describes would hand the formal's adapter the value's 38-digit
    /// container image (<c>CALL "Q" USING BY CONTENT FUNCTION MAX(W 0)</c>, W 1.25, showed <c>+0.00</c> in a PIC S9V99 formal). It
    /// lands through the formal in both regimes, as a BY VALUE one does, so the formal holds the value
    /// <c>MOVE FUNCTION MAX(W 0) TO formal</c> or a COMPUTE would give it.</para></summary>
    private static CobolArg[] LandArguments(CobolArg[] args, BoundaryItem[] formals, bool specifiedProgram, bool checking)
    {
        CobolArg[]? landed = null;
        for (int i = 0; i < args.Length && i < formals.Length; i++)
        {
            var a = args[i];
            if (a.Carrier.IsNull || formals[i].Landing is null) continue;
            if (!(a.Mode is CobolPassMode.Value || a.Mode is CobolPassMode.Content && (specifiedProgram || a.Sending is { Computed: true }))) continue;
            var to = formals[i].Land(a, checking);
            if (to == a) continue;
            landed ??= (CobolArg[])args.Clone();
            landed[i] = to;
        }
        return landed ?? args;
    }
}
