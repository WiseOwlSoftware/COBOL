// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;


/// <summary>The synthesized run-unit backing of one EXTERNAL record (ISO §2023:13.18.22 / §2023:8.6.7): the emitter
/// renders <c>private StorageCell {CellClrName} =&gt; ExternalTable.Cell({ExternalName}, «factory of the seeded cell»);</c>
/// and every reference windows it through the Tier-B view machinery. <see cref="Record"/> carries the record's own
/// DataItem, which is all the emitter needs: the seed is composed by the one Tier-B seeder
/// (<c>ImageInitializer.ImageInitOf</c>), with VALUEs suppressed for a plain external item, whose VALUE takes
/// effect only during INITIALIZE, not at initial state (§2023:13.18.63.4 GR4a), and honoured for a CONSTANT RECORD,
/// which §2023:11.9.10.4 GR7 does initialize at initial state (the one external exception: external WS items are not
/// initialized at initial state "except for those with the CONSTANT RECORD clause").</summary>
/// <param name="BackingClrName">The emitted member that views the cell's characters, the backing every window of the record
/// is over (<c>RedefinesClass.BackingClrName</c>).</param>
/// <param name="CellClrName">The <c>StorageCell</c> property that is the record's storage
/// (<c>RedefinesClass.BackingCellClrName</c>), the cell holds both halves of the one shared area, its byte image
/// and its managed slots, so a pointer-class member of an external record addresses the same storage every other
/// describer does.</param>
/// <param name="ExternalName">The externalized record-name (§2023:8.6.7), by which every program of the run unit reaches the
/// one cell.</param>
/// <param name="Width">The cell's size in bytes: the widest of the record and every description laid over its area.</param>
/// <param name="Record">The level-01 item with the EXTERNAL clause.</param>
public sealed record CallExternalBacking(string BackingClrName, string CellClrName, string ExternalName, int Width,
                                         DataItem Record);
