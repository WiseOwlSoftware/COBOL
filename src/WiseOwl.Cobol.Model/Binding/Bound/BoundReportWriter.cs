// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── Report Writer verbs (ISO §2023:14.9.21 / §2023:14.9.16 / §2023:14.9.46; REPORT_WRITER_DESIGN §5) ────────────────

/// <summary><c>INITIATE report-name…</c> (ISO §2023:14.9.21): each report's counters/sum counters reset and the
/// report becomes active (GR1/GR4); a multi-name statement unrolls in written order (GR5).</summary>
public sealed record BoundInitiate(IReadOnlyList<ReportModel> Reports) : BoundStatement;

/// <summary><c>GENERATE {detail | report-name}</c> (ISO §2023:14.9.16): detail reporting prints one instance of
/// <paramref name="Detail"/> after control-break/page-fit processing (GR1); a null detail is SUMMARY reporting
/// (GR2 — the report-name form, same processing with no detail printed). <paramref name="SummaryDetail"/> is the detail
/// group a SUMMARY statement still subtotals for and processes without printing (its USE BEFORE REPORTING procedure runs,
/// §1985:XIII.3.20.4 GR11b): §1985:XIII.3.20.4 GR11 processes "a GENERATE report-name statement" of a
/// report with exactly one detail group "as though a GENERATE data-name statement were being executed", its step a) being
/// "any subtotalling that has been designated for the detail report group" (a SUM ... UPON that group), and §2023:14.9.16.4
/// GR2 gives the report-name form "the same processing as for a GENERATE data-name statement for the same report, except
/// that no detail is printed". Null for the detail form and for a report that does not have exactly one
/// named detail.</summary>
public sealed record BoundGenerate(ReportModel Report, ReportGroupModel? Detail, ReportGroupModel? SummaryDetail) : BoundStatement;

/// <summary><c>SUPPRESS PRINTING</c> (ISO §2023:14.9.45): inhibit the PRINTING of the current instance of the report
/// group named by the lexically-enclosing USE BEFORE REPORTING procedure (GR1/SR1). <paramref name="Group"/> IS
/// that group and <paramref name="Report"/> its owning report, both resolved at bind time (the target group is a
/// static, lexical property — GR1: "only for the report group named in the USE procedure within which the
/// SUPPRESS statement appears"). The per-instance suppression itself is a RUNTIME effect (GR2): the emitted call
/// names the group, and the engine honours it only while THAT group's own hook is running,
/// inhibiting print lines, page advance, NEXT GROUP, and LINE-COUNTER changes (GR3 a–d) — but NOT sum-counter
/// accumulation (GR7) or the end-of-group sum reset (GR2; only PRESENT WHEN / OCCURS DEPENDING absence skips the
/// reset, §2023:13.18.54.4 GR10).</summary>
public sealed record BoundSuppress(ReportModel Report, ReportGroupModel Group) : BoundStatement;

/// <summary><c>TERMINATE report-name…</c> (ISO §2023:14.9.46): final control footings + report footing, report →
/// inactive (GR3); unrolls in written order (GR4); does NOT close the file (GR6).</summary>
public sealed record BoundTerminate(IReadOnlyList<ReportModel> Reports) : BoundStatement;
