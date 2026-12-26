// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;


/// <summary>
/// One PROCEDURE DIVISION USING formal parameter (ISO §2023:14.2.2 SR1 — a level-01/77 LINKAGE item) and its
/// caller-storage carrier (INTERPROGRAM_DESIGN D1/D2).
/// </summary>
/// <param name="Item">The LINKAGE-section 01/77 item the header USING operand names.</param>
/// <param name="Position">The 0-based positional slot (ISO §2023:14.2.3 GR2 — correspondence is positional, never by name).</param>
/// <param name="CarrierField">The emitted <c>ManagedPointer&lt;T&gt;</c> field name (<c>__lnk{Uid}</c> — Uid-keyed so a
/// contained program's ref-bridge of a GLOBAL formal cannot collide with its own formals).</param>
/// <param name="CarrierResident">True when the formal is CARRIER-RESIDENT: an elementary formal whose every
/// reference reads/writes the caller's storage through <c>carrier.Value</c> (the design's "one unavoidable
/// indirection" — per-access aliasing per ISO §2023:14.2.3 GR8). False for a group formal, a REDEFINED elementary
/// formal and an addressed one: those are AREA formals (<see cref="IsArea"/>), whose description is laid over the
/// argument's own storage cell — or, for a variable-length group the cell cannot carry, the one formal shape that
/// still round-trips its §2023:8.5.1.12 image at the activation boundary.</param>
/// <param name="ByValue">True when the header names this formal in a BY VALUE phrase (ISO §2023:14.2.2 using-phrase;
/// §2023:14.2.3 GR4 transitivity resolved at bind). The activated element then operates on a VALUE COPY — a detached
/// cell conformed to the formal's description (§2023:14.2.3 GR10: the argument is the sending operand of a COMPUTE
/// without ROUNDED into the allocated record); the callee's stores never reach the caller's storage.</param>
public sealed record LinkageFormal(DataItem Item, int Position, string CarrierField, bool CarrierResident,
    bool ByValue = false, bool Optional = false)
{
    /// <summary>The presence fact every consumer reads (§2023:8.8.4.8.4 GR1) — the program arm's null carrier.</summary>
    public OmittedProbe Probe => new OmittedProbe.Carrier(CarrierField);

    /// <summary>⛔ True for an AREA formal: its class is described like a BASED item's, and its carrier
    /// field IS that item's implicit data-address pointer, set at activation to the argument's own storage area
    /// (<c>CobolArgAdapt.Area</c>) — ISO §2023:14.2.3 GR8, "the activated runtime element operates as if the formal
    /// parameter occupies the same storage area as the argument". Derived from the class the binder claimed
    /// (<c>PtrBindBasedAndAddressablesPass</c>), so the emitter and the binder cannot disagree about which
    /// formals are areas.</summary>
    public bool IsArea => FormalCarrier.IsAreaFormal(Item, CarrierResident);

    /// <summary>⛔ The member holding a BY REFERENCE carrier-resident formal's ARGUMENT AREA — the
    /// <c>CobolArg.Area</c> it arrived with, or null when its argument's storage is not a cell. The formal's storage IS
    /// that area (ISO §2023:14.2.3 GR8), so a forward of the formal BY REFERENCE passes it on and an area formal of the next
    /// activated element is laid over the same positions; without it the forward crossed through the carrier alone and
    /// that area formal held a copy whose copy-back undid every store made through another description meanwhile.</summary>
    public string ArgumentAreaField => $"__lna{Item.Uid}";

    /// <summary>True when the formal keeps <see cref="ArgumentAreaField"/>: a carrier-resident BY REFERENCE formal (an
    /// area formal's carrier IS its area; a BY VALUE formal's storage is a detached copy, §2023:14.2.3 GR10).</summary>
    public bool KeepsArgumentArea => CarrierResident && !ByValue;
}
