// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;


/// <summary>
/// One PROCEDURE DIVISION USING formal parameter (ISO §2023:14.2.2 SR1, a level-01/77 LINKAGE item) and its
/// caller-storage carrier.
/// </summary>
/// <param name="Item">The LINKAGE-section 01/77 item the header USING operand names.</param>
/// <param name="Position">The 0-based positional slot (ISO §2023:14.2.3 GR2, correspondence is positional, never by name).</param>
/// <param name="CarrierField">The emitted <c>ManagedPointer&lt;T&gt;</c> field name (<c>__lnk{Uid}</c>, Uid-keyed so a
/// contained program's ref-bridge of a GLOBAL formal cannot collide with its own formals).</param>
/// <param name="CarrierResident">True when the formal is carrier-resident: an elementary formal whose every
/// reference reads/writes the caller's storage through <c>carrier.Value</c> (one indirection per access, which
/// gives the per-access aliasing of ISO §2023:14.2.3 GR8). False for a group formal, a redefined elementary
/// formal and an addressed one: those are area formals (<see cref="IsArea"/>), whose description is laid over the
/// argument's own storage cell. A variable-length group the cell cannot carry is the exception: it is the one
/// formal shape that round-trips its §2023:8.5.1.12 image at the activation boundary.</param>
/// <param name="ByValue">True when the header names this formal in a BY VALUE phrase (ISO §2023:14.2.2 using-phrase;
/// §2023:14.2.3 GR4 transitivity resolved at bind). The activated element then operates on a VALUE COPY, a detached
/// cell conformed to the formal's description (§2023:14.2.3 GR10: the argument is the sending operand of a COMPUTE
/// without ROUNDED into the allocated record); the callee's stores never reach the caller's storage.</param>
/// <param name="Optional">True when the header writes the OPTIONAL phrase for this formal, so an activation may omit its
/// argument.</param>
public sealed record LinkageFormal(DataItem Item, int Position, string CarrierField, bool CarrierResident,
    bool ByValue = false, bool Optional = false)
{
    /// <summary>The presence fact every consumer reads (§2023:8.8.4.8.4 GR1): the program arm's null carrier.</summary>
    public OmittedProbe Probe => new OmittedProbe.Carrier(CarrierField);

    /// <summary>True for an area formal: its class is described like a BASED item's, and its carrier
    /// field is that item's implicit data-address pointer, set at activation to the argument's own storage area
    /// (<c>CobolArgAdapt.Area</c>), ISO §2023:14.2.3 GR8, "the activated runtime element operates as if the formal
    /// parameter occupies the same storage area as the argument". Derived from the class the binder claimed
    /// (<c>PtrBindBasedAndAddressablesPass</c>), so the emitter and the binder cannot disagree about which
    /// formals are areas.</summary>
    public bool IsArea => FormalCarrier.IsAreaFormal(Item, CarrierResident);

    /// <summary>The member holding a BY REFERENCE carrier-resident formal's argument AREA: the
    /// <c>CobolArg.Area</c> it arrived with, or null when its argument's storage is not a cell. The formal's storage is
    /// that area (ISO §2023:14.2.3 GR8), so a forward of the formal BY REFERENCE passes it on and an area formal of the next
    /// activated element is laid over the same positions. A forward through the carrier alone would leave that
    /// area formal holding a copy, whose copy-back would undo any store made through another description meanwhile.</summary>
    public string ArgumentAreaField => $"__lna{Item.Uid}";

    /// <summary>The static member holding the characters the formal has when no activation supplied it (docs/conformance DOC-A.1-116): one text for every instance, so an
    /// activation that makes an instance of its own (a function, an INITIAL or RECURSIVE program) does not compose what its argument then replaces.</summary>
    public string UnboundField => $"__lnu{Item.Uid}";

    /// <summary>True when the formal keeps <see cref="ArgumentAreaField"/>: a carrier-resident BY REFERENCE formal (an
    /// area formal's carrier is its area; a BY VALUE formal's storage is a detached copy, §2023:14.2.3 GR10).</summary>
    public bool KeepsArgumentArea => CarrierResident && !ByValue;
}
