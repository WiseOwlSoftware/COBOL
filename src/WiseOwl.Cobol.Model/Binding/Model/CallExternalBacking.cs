// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;


/// <summary>The synthesized run-unit backing of one EXTERNAL record (ISO §2023:13.18.22 / §2023:8.6.7): the emitter
/// renders <c>private StorageCell {CellClrName} =&gt; ExternalStore.Cell({ExternalName}, «factory of the seeded cell»);</c>
/// and every reference windows it through the Tier-B view machinery. <see cref="Record"/> carries the record's own
/// DataItem, which is ALL the emitter needs: the seed is composed by the ONE Tier-B seeder
/// (<c>ImageInitializer.ImageInitOf</c>), with VALUEs suppressed for a plain external item — whose VALUE takes
/// effect only during INITIALIZE, not at initial state (§2023:13.18.63.4 GR4a) — and honoured for a CONSTANT RECORD,
/// which §2023:11.9.10.4 GR7 DOES initialize at initial state (the one external exception: external WS items are not
/// initialized at initial state "except for those with the CONSTANT RECORD clause"). ⛔ There is no precomputed
/// InitImage field any more: it was a SECOND seeder, hand-rolled in the binder from a char-fill model that
/// predated the pinned byte forms.</summary>
/// <param name="CellClrName">The <c>StorageCell</c> property that is the record's storage
/// (<c>RedefinesClass.BackingCellClrName</c>) — the cell holds BOTH halves of the one shared area, its byte image
/// and its MANAGED SLOTS, so a pointer-class member of an external record addresses the same storage every other
/// describer does.</param>
public sealed record CallExternalBacking(string BackingClrName, string CellClrName, string ExternalName, int Width,
                                         DataItem Record);
