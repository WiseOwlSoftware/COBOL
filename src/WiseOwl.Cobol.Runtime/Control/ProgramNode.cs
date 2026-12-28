// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>One registered program or function unit of a run unit (<see cref="ProgramCatalog"/>, which registers it): its identity and attributes, its instance factory and cached instance, its activation state and its registered
/// boundary descriptions. <see cref="ProgramTable"/> activates and cancels it.</summary>
internal sealed class ProgramNode
{
    public required string Path;        // containment path id (OutermostPath / ContainedPath), unique run-unit-wide
    public required string Name;        // program-name-1 / user-function-name-1 as written: what FUNCTION
                                        // MODULE-NAME reports (§2023:15.65.4 RV4 determination, docs/conformance DOC-A.1-135)
                                        // and what a diagnostic names. Never the AS literal.
    public required string CallName;    // the name externalized to the operating environment (§2023:8.3.2.2 GRL2.2: the
                                        // PROGRAM-ID/FUNCTION-ID `AS literal-1` when one is written, else Name.
                                        // §2023:14.9.4.4 GR3b routes CALL/CANCEL/ENTRY resolution through §2023:8.3.2.2, so
                                        // this is the name they match (per-outermost unique, §2023:8.4.6.3).
    public ProgramNode? Container;      // the unit that directly contains it; null for an outermost one
    public ProgramNode? OutermostContainer;   // null for an outermost unit (Outermost)
    public required string Module;      // the registrar of the module that registered it (Cobol.<S>.__CobolModule):
                                        // what a refused duplicate names (§2023:8.3.2.2; ProgramCatalog.RegisterModule)
    public bool Initial, Common, Recursive;
    public required Func<ICobolProgram?, ICobolProgram> Factory;   // parent instance → new instance
    public Type? InstanceType;          // the generated class of its instances, once one was created: whose code a stack frame is
                                        // (TerminationPlace)
    public ICobolProgram? Instance;     // the cached (last-used) instance; null = initial state on next CALL
    public Action? StaticReset;         // re-initializes a RECURSIVE unit's static working-storage (§2023:13.5.4 GR1
                                        // static data is in the storage object Factory gives every instance, so
                                        // dropping Instance alone cannot realize §2023:14.9.5.4 GR3 / §2023:14.6.2.3.2 for it)
    /// <summary>A FUNCTION-ID unit: its name is a function-name, invisible to program-name lookups
    /// (§2023:8.4.6.3 first paragraph).</summary>
    public bool IsFunction;
    public int Active;                  // activation depth (GR3f recursion check; GR5 cancel-active check)
    public bool MainActive;             // one of Active's activations is the run unit's main activation
                                        // (ActivateMain), which no CALL entered: §1985:X.5.3.4 GR5 forbids a CANCEL
                                        // only of a program "that has been called" and not exited
    public bool CalledSinceCancel;      // §2023:14.9.5.4 GR7's own predicate: false = "has not been called in this
                                        // run unit" or "is at present canceled". NOT derivable from Instance:
                                        // a returned RECURSIVE activation restores a NULL slot while the unit
                                        // still holds run-state to cancel.
    public bool ExternalsDescribed;     // its external descriptions are registered in this run unit (ExternalTable), where
                                        // they outlive a CANCEL as the external items do (§2023:14.9.5.4 GR8)
    public int FormalCount = -1;        // §2023:14.8.2.1: declared formals; -1 = not registered
    public int RequiredCount;           // formals minus the trailing OPTIONAL run (the omissible tail)
    public bool ArgMismatchChecking;    // the activated half of GR3d's enabled-in-both gate (TURN at PD entry)
    public BoundaryItem? Returning;     // §2023:14.8.3.1: the RETURNING item's registered description (one that states nothing included); null = the header has none
    public BoundaryItem[]? Formals;     // §2023:14.8.2: each formal's registered description, in order; null = none stated
    public string? Signature;           // the identity of a function's signature, which a function-pointer's prototype states too
                                        // (§2023:13.18.60.4 GR26; ProgramAddresses.FunctionSignatureMatches); null for a program
    public List<ProgramNode> Children = [];    // contained programs, source order (GR4 cancels in reverse)
    /// <summary>The programs an outermost unit contains, directly or indirectly, by <see cref="CallName"/>, which is unique among them (§2023:8.4.6.3); null for a contained
    /// unit and for one that contains none.</summary>
    public Dictionary<string, ProgramNode>? ContainedByName;
    /// <summary>The unit's place in its outermost program and that of the last unit it contains, itself when it contains none: the units are numbered a container before its
    /// containees and each container's one after the other (<see cref="ProgramCatalog"/>, when it commits the module).</summary>
    public int Position, LastContained;

    /// <summary>The outermost unit of the compilation unit, this one when nothing contains it.</summary>
    public ProgramNode Outermost => OutermostContainer ?? this;

    /// <summary>Whether this unit contains <paramref name="other"/>, a unit of the same outermost program, directly or indirectly.</summary>
    public bool Contains(ProgramNode other) => other.Position > Position && other.Position <= LastContained;
}
