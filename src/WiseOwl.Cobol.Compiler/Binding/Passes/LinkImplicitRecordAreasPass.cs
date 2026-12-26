// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The LinkImplicitRecordAreas pass of the per-unit resolve pipeline (TypesExpanded to TypesExpanded): every implicitly shared record
/// area is linked once the records are composed. The level-1 entries of one FD or SD (§2023:13.18.33.4 GR3), the files of one
/// record-area SAME clause (§2023:12.4.6.4.4 GR2) and the records of one CD (§2002:A.1.2.2 SR9) are implicit redefinitions of one area,
/// and a record with no character window (<see cref="Model.RecordLayout.IsOutOfLineRecord"/>, determination D-FRA) is linked into none.
/// </summary>
/// <remarks>
/// <para><b>Why after ExpandTypes</b>. Whether a record has a character window is a fact of its composed description:
/// a record written <c>01 RP TYPE PTR-T.</c> or <c>01 RP SAME AS P.</c> is a pointer "as though the data description identified by
/// type-name-1 had been coded in place" (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1), and the composition runs in
/// <see cref="ExpandTypesPass"/>. The links are not made while the FD, the I-O-CONTROL paragraph and the CD bind: there a
/// TYPE-declared pointer record has no PICTURE category yet, so it would be linked into the area's class and staged COBOL0899, while the
/// same record written <c>USAGE POINTER</c> compiles. It runs before every pass that reads a redefinition or measures an item.</para>
/// </remarks>
internal sealed class LinkImplicitRecordAreasPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "LinkImplicitRecordAreas";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    /// <remarks>Its subjects are two facilities, the files (FD, SD, SAME RECORD AREA) and the communication descriptions, and a
    /// pass declares exactly one (<c>PassFacilityDriftTests</c>), so it serves <see cref="PassFacility.Always"/>; its body is
    /// two short loops over the declared files and CDs, which visit nothing in a unit that has neither.</remarks>
    public PassFacility Serves => PassFacility.Always;

    /// <inheritdoc/>
    public void Run(DataBinder binder)
    {
        binder.FileSection.LinkRecordAreas();
        binder.IoControl.LinkSameRecordAreas();
        binder.Communication.LinkRecordAreas();
    }
}
