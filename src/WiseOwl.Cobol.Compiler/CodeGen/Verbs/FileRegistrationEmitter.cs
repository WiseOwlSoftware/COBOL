// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.CodeGen.Emit;
using WiseOwl.Cobol.Compiler.CodeGen.Roslyn;

namespace WiseOwl.Cobol.Compiler.CodeGen.Verbs;

using static WiseOwl.Cobol.Compiler.CodeGen.Emit.EmitText;

/// <summary>The file connector registrations of a unit, one per SELECTed file, split by organization over the two file-I/O emitters
/// (kb/Work PB6264): the sweep belongs to neither, so it sits above both and neither emitter references the other's registration.</summary>
internal sealed class FileRegistrationEmitter(EmitContext ctx, SequentialIoEmitter seqIo, KeyedIoEmitter keyedIo)
{
    /// <summary>Emit one <c>Register</c> per SELECTed file (at <c>Main</c> start): a sequential file and a report file here, over the
    /// sequential emitter's area, record-format and sharing registrations; a relative or indexed file through the keyed emitter's
    /// <see cref="KeyedIoEmitter.EmitRegistration"/>. The ASSIGN target becomes a host path at run time (the runtime's
    /// <c>ResolveHostPath</c>); the record width is the FD record-area image width.</summary>
    public void EmitFileRegistration(CodeWriter w)
    {
        foreach (var file in ctx.Data.Files.Declared)
        {
            if (file.IsSortMerge) continue;   // an SD is the runtime's sort work (ISO §2023:13.4.6; D-SWK) — never a host file
            // ⛔ THE RECORD-LESS ARM IS DECIDED ONCE, ABOVE THE ORGANIZATION SPLIT (kb/Work PB345). It used to be
            // asked TWICE and answered differently — here it registered only a REPORT file, and
            // KeyedIoEmitter.EmitRegistration returned outright — so a legal record-description-less FD
            // (ISO §2023:13.4.5.3 SR3) produced NO file connector on either arm and its first I-O verb aborted the run
            // unit. Since PB345 every such FD carries §2023:14.9.30.4 GR6's implied record description, synthesized at
            // bind time (FileControlBinder.MaterializeImpliedRecord), so exactly TWO shapes reach here with no record:
            //   • a REPORT FILE, which legally has none (ISO §2023:9.1.22 / §2023:13.18.46 / §2023:13.4.5.3 SR8) and MUST still
            //     register, or its OPEN falls through to the keyed registries and the report engine's writes go
            //     into a void (the silent-OPEN-no-op hazard, REPORT_WRITER_DESIGN §7); its record width
            //     is the widest hosted report's line width;
            //   • a SELECT with NO file description entry at all, which §2023:13.4.5.4 GR1 leaves connector-less and
            //     the front end has already diagnosed — there is nothing to register.
            if (file.Records.Count == 0)
            {
                if (file.IsReportFile)
                {
                    int width = Math.Max(1, ctx.Data.Reports.Declared
                        .Where(r => ReferenceEquals(r.File, file))
                        .Select(r => r.LineWidth).DefaultIfEmpty(1).Max());
                    // The width is the widest RD's LINE WIDTH, not a record length: the connector is registered as a
                    // file with NO record description, so no rule comparing its bytes with a record length (the
                    // layout notice) applies to it (kb/Work PB677).
                    w.Line($"{RuntimeApi.FileRegisterReport(FileKeyExpr(file), CsLiteral(file.AssignTarget), $"{width}", file.Optional ? "true" : "false", ctx.Data.DialectLevel, CsLiteral(file.SelectName))};");
                    // ⛔ The SAME connector properties every other registration declares (kb/Work PB643): a report
                    // file has input-output areas (§2023:12.4.5.14.3 GR1), §2023:13.4.5.2 Format 3 prints CODE-SET for it
                    // (§2023:13.18.13.4 GR1 converts "during output operations"), and its SELECT is a Format 3 entry
                    // that may write SHARING / LOCK MODE (§2023:12.4.5.15, §2023:12.4.5.9). This arm used to `continue` past
                    // all three, so `FD RPT CODE-SET IS EB REPORT IS R` wrote native "ABC" where the EBCDIC medium
                    // holds C1C2C3, and a report file declared SHARING WITH ALL OTHER refused a reader '61' as if it
                    // had written no clause.
                    SequentialIoEmitter.EmitAreaRegistrations(w, file);
                    seqIo.EmitSharingRegistration(w, file);
                }
                continue;
            }
            if (!file.IsSequential) { keyedIo.EmitRegistration(w, file); seqIo.EmitSharingRegistration(w, file); continue; }   // relative/indexed connectors
            bool lineSeq = file.Organization == FileOrganization.LineSequential;
            // A variable-length file registers its record-size bounds (ISO §2023:13.18.43.4 GR9/GR10) — the connector
            // length-frames its records and enforces the GR14 '44' boundary checks.
            // A variable-length record (D-FRA; kb/Work PB981) implies Format 2 (§2023:13.18.43.4 GR5) and reaches past
            // the character area, so the connector learns the record descriptions' own maximum (GR14/GR15's
            // truncation bound) separately from the area width it pads to.
            string vary = file.RecordSizeVaries ? $", {file.VaryMin}, {file.VaryMax}" : "";
            int recordMax = file.RecordMax > file.RecordWidth ? file.RecordMax : 0;
            w.Line($"{RuntimeApi.FileRegister(FileKeyExpr(file), CsLiteral(file.AssignTarget), $"{file.RecordWidth}", lineSeq ? "true" : "false", file.Optional ? "true" : "false", ctx.Data.DialectLevel, vary, CsLiteral(file.SelectName), recordMax, file.WrittenWithAdvancing)};");
            SequentialIoEmitter.EmitAreaRegistrations(w, file);
            seqIo.EmitRecordFormatRegistration(w, file);
            seqIo.EmitSharingRegistration(w, file);
        }
    }
}
