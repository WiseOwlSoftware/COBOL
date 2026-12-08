// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The runtime backends of the last-exception interrogation functions — FUNCTION EXCEPTION-STATUS (ISO
/// §2023:15.33), EXCEPTION-LOCATION (§2023:15.30), EXCEPTION-STATEMENT (§2023:15.32), and the no-argument EXCEPTION-FILE
/// (§2023:15.28) — rendering <see cref="ExceptionState"/> per each function's returned-value rules. The national
/// twins (EXCEPTION-FILE-N §2023:15.29 / EXCEPTION-LOCATION-N §2023:15.31 — ISO defines no -N twin for
/// EXCEPTION-STATEMENT/-STATUS) are the SAME renderings projected to the national repertoire through the ONE
/// <see cref="CobolIntrinsics.NationalOf"/> translator (§2023:15.66.4): each -N section's "converted at runtime to
/// the runtime national character set" IS that alphanumeric→national conversion, and under the Annex A.1
/// item-33 determination (both repertoires UTF-16; the correspondence is the total identity, PB59) every code
/// point keeps its value. The compiler-side difference is the result CATEGORY — the catalog's National rows
/// drive Table-16 MOVE/compare legality.
/// </summary>
[GeneratedCodeCallable]
public static class EcFunctions
{
    /// <summary>FUNCTION EXCEPTION-STATUS (§2023:15.33.3 RV1): a 31-character left-justified uppercase
    /// exception-name (space-filled), or 31 spaces when the last exception status indicates no exception.</summary>
    [GeneratedCodeCallable]
    public static string Status() =>
        (ExceptionState.LastName ?? "").PadRight(31)[..31];

    /// <summary>FUNCTION EXCEPTION-LOCATION (§2023:15.30.3): one space when no location information was saved (r1 —
    /// the enabling TURN lacked WITH LOCATION; this implementation's documented §2023:15.30.3-r1 choice is to save
    /// none) or when no exception was raised (r2a); else the saved three-part location string (r2b:
    /// "element-name; paragraph[ OF section]|section; line-id", built by the compiler at the raise site).</summary>
    [GeneratedCodeCallable]
    public static string Location() =>
        ExceptionState.LastName is null ? " " : ExceptionState.LastLocation ?? " ";

    /// <summary>The length of FUNCTION EXCEPTION-STATEMENT at an edition: 63 from 2023 (§2023:15.32.3 RV1/RV2), 31 at 2002
    /// and 2014 (§2002:15.27.2 RV1/RV2; §2014:15.29.2 RV1/RV2) — <see cref="DialectBehavior.ExceptionStatementIs63Characters"/>.</summary>
    public static int StatementLength(int editionYear) =>
        DialectBehaviors.IsActive(DialectBehavior.ExceptionStatementIs63Characters, editionYear) ? 63 : 31;

    /// <summary>FUNCTION EXCEPTION-STATEMENT (§2023:15.32.3; §2002:15.27.2; §2014:15.29.2): <paramref name="length"/> spaces when
    /// no location information was saved (RV1); else the uppercase statement name, left-justified and space-filled to
    /// <paramref name="length"/> (RV2). The compiler passes <see cref="StatementLength"/> of the compiled edition.</summary>
    [GeneratedCodeCallable]
    public static string Statement(int length) =>
        ExceptionState.LastName is null || ExceptionState.LastStatement is null
            ? new string(' ', length)
            : ExceptionState.LastStatement.ToUpperInvariant().PadRight(length)[..length];

    /// <summary>FUNCTION EXCEPTION-FILE with no argument (§2023:15.28.4 RV1): <c>"00"</c> when the last exception is
    /// not an EC-I-O condition (r1a — including the no-exception state); two spaces when the EC-I-O condition
    /// originated from RAISE / EXIT RAISING / GOBACK RAISING (r1b — there is no file connector); else the
    /// two-character I-O status followed by the file-name as specified in the SELECT clause (r1c). The stored
    /// connector key carries the per-program qualification prefix (<c>PROG::NAME</c> / <c>::EXT::NAME</c> — an
    /// emit-side namespace, CSharpEmitter.Call.cs); the SELECT-spelled name is the part after the last
    /// <c>::</c>, stripped here so the one stored key serves both dispatch and display.</summary>
    [GeneratedCodeCallable]
    public static string File()
    {
        // r1b's result, two spaces: a RETURNED VALUE the rule defines, not a §2023:15.3 substitute for a broken argument
        // (ArgumentSubstituteDriftTests reads the Intrinsics folder, which this family joined by kb/Work PB2743).
        const string NoFileConnector = "  ";
        string? name = ExceptionState.LastName;
        if (name is null || !ExceptionCatalog.IsIoName(name)) return "00";          // r1a
        if (ExceptionState.LastFile is not { } file) return NoFileConnector;         // r1b — RAISE-originated
        // r1c — "the file-name exactly as specified in the SELECT clause": the connector's registered SelectName
        // (kb/Work PB63 — a "::" strip of the registry KEY used to upper-case an EXTERNAL name and keep an OBJECT
        // file's per-instance "#N" suffix).
        return (ExceptionState.LastIoStatus ?? "  ") + IO.CobolFile.SelectNameOf(file);   // r1c
    }

    /// <summary>FUNCTION EXCEPTION-FILE-N with no argument (§2023:15.29.4 RV1) — the national twin of
    /// <see cref="File"/>: two national zeros when the last exception is not an EC-I-O condition (r1a),
    /// two national spaces for a RAISE / EXIT RAISING / GOBACK RAISING origin (r1b), else the two-character
    /// I-O status "in national characters" followed by the SELECT-spelled file-name "converted at runtime to
    /// the runtime national character set" (r1c). That conversion is the ONE alphanumeric→national repertoire
    /// translation (<see cref="CobolIntrinsics.NationalOf"/>, §2023:15.66.4) applied to the SAME <see cref="File"/>
    /// rendering — one mechanism, never a second EC formatter; digits/spaces/Latin-1 names keep their code
    /// points (D-N4). The 2023 file-connector-argument form (r2, E.3.3 item 26) is a PHASE-13 leg and renders
    /// loud compiler-side, like the base function's (VCR rows 68/69).</summary>
    [GeneratedCodeCallable]
    public static string FileN() => CobolIntrinsics.NationalOf(File());

    /// <summary>FUNCTION EXCEPTION-FILE(file-connector-name) (§2023:15.28.4 RV2, COBOL-2023): the NAMED connector's I-O
    /// status + SELECT-spelled name (r2b), or two alphanumeric spaces when it was never opened/attempted/accessed
    /// (r2a). Unlike the no-argument form this reads the connector directly, not the last-exception register.</summary>
    [GeneratedCodeCallable]
    public static string File(string connectorKey) => IO.CobolFile.ExceptionFile(connectorKey);

    /// <summary>FUNCTION EXCEPTION-FILE-N(file-connector-name) (§2023:15.29.4 RV2) — the national twin: the SAME
    /// <see cref="File(string)"/> rendering through the ONE alphanumeric→national repertoire translation.</summary>
    [GeneratedCodeCallable]
    public static string FileN(string connectorKey) => CobolIntrinsics.NationalOf(File(connectorKey));

    /// <summary>FUNCTION EXCEPTION-LOCATION-N (§2023:15.31.3) — the national twin of <see cref="Location"/>: one
    /// national space when no location information was saved (r1 — the same documented §2023:15.30.3-r1 choice) or
    /// when no exception was raised (r2a); else the saved three-part location string "converted at runtime to
    /// the runtime national character set" (r2b) — the ONE <see cref="CobolIntrinsics.NationalOf"/> repertoire
    /// translation over the SAME <see cref="Location"/> rendering.</summary>
    [GeneratedCodeCallable]
    public static string LocationN() => CobolIntrinsics.NationalOf(Location());
}
