// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The static facade over the run unit's <see cref="ExternalTable"/> (the emitted surface — generated programs
/// call <c>ExternalStore.Cell(name, image)</c>; kept name-stable pre-G8). Forwards to
/// <c>RunUnit.Current.External</c>.
/// </summary>
[GeneratedCodeCallable]
public static class ExternalStore
{
    /// <inheritdoc cref="ExternalTable.Cell(string, string)"/>
    [GeneratedCodeCallable]
    public static StorageCell Cell(string name, string initialImage) => RunUnit.Current.External.Cell(name, initialImage);

    /// <inheritdoc cref="ExternalTable.Cell(string, Func{StorageCell})"/>
    [GeneratedCodeCallable]
    public static StorageCell Cell(string name, Func<StorageCell> create) => RunUnit.Current.External.Cell(name, create);

    /// <summary>Register one external description at an activation entry and run the §2023:14.8.4 conformance check.
    /// The gate realizes §2023:14.8.4.1's both-elements rule: the ACTIVATING element's mask (latched by the activation
    /// boundary into the running activation's <see cref="Exceptions.ActivationContext.ActivatorExternalMask"/>)
    /// ANDed with <paramref name="selfMask"/>, the activated element's own before-Environment-division TURN mask — each
    /// EC-EXTERNAL condition pairs independently, bitwise.</summary>
    [GeneratedCodeCallable]
    public static void Describe(string describer, string name, ExternalDescriptor desc, int selfMask)
    {
        var unit = RunUnit.Current;
        unit.External.Describe(describer, name, desc,
            (Exceptions.ExternalChecks)(unit.Modules.Running.ActivatorExternalMask & selfMask));
    }

    /// <summary>⛔ THE METHOD ACTIVATION BOUNDARY's external-item check (ISO §2023:14.9.23.4 GR7d) — the INVOKE
    /// twin of <c>ProgramTable.CallProgram</c>'s GR3e step, run by a generated method's prologue BEFORE control is
    /// transferred to it (GR7 e). A method has no external items of its own (§2023:13.4.3 SR1 keeps a FILE SECTION out of a
    /// method, and a method WORKING-STORAGE EXTERNAL item is refused), so <paramref name="describe"/> registers the
    /// external items of the factory or instance definition that contains it — the ones its statements reference.
    /// §2023:14.8.4.1's pair: the ACTIVATING half is the INVOKE statement guard's checking flags
    /// (<c>ExceptionEngine.ExternalActivatingMask</c>), latched as the activator mask for the registrations, and the
    /// activated method's half is <paramref name="selfMask"/>, folded at bind time before the method's Environment
    /// division. A detected violation is "the method invocation is not successful" and GR7 g)'s exception processing:
    /// the condition leaves as a <see cref="Exceptions.CobolFatalException"/> carrying its Table 13 name, which the
    /// INVOKE statement's guard selects on exactly as it does EC-OO-METHOD and EC-OO-UNIVERSAL (an INVOKE has no
    /// ON EXCEPTION phrase, so the CALL boundary's <see cref="CobolCallException"/> partition does not apply).
    /// <para>Where the pair enables nothing, the activation only registers, which the run unit needs once for each
    /// <paramref name="describer"/> (<see cref="ExternalTable.IsDescribed"/>): the descriptions are constants of the
    /// definition.</para>
    /// <para>⛔ The one activation fact set without a frame of its own: GR7d precedes GR7e, so the check runs
    /// BEFORE the method's frame is pushed (no module-stack frame exists for an activation that is not successful), and the
    /// activating half rides on the running context for the registrations alone and is handed back after them.</para></summary>
    [GeneratedCodeCallable]
    public static void DescribeAtMethodActivation(string describer, Action<int> describe, int selfMask)
    {
        var unit = RunUnit.Current;
        int activatingMask = unit.Exceptions.ExternalActivatingMask;
        if ((activatingMask & selfMask) == 0 && unit.External.IsDescribed(describer)) return;
        var invoker = unit.Modules.Running;
        unit.Modules.Running = invoker with { ActivatorExternalMask = activatingMask };
        try
        {
            describe(selfMask);
            unit.External.NoteDescribed(describer);
        }
        catch (CobolCallException x) { throw new Exceptions.CobolFatalException(x.EcName, x.Message); }
        finally { unit.Modules.Running = invoker; }
    }
}
