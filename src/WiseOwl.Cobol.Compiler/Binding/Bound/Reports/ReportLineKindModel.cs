// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>The LINE clause form of one report line (ISO §2023:13.18.35; the NEXT PAGE phrase is a flag on the line,
/// <see cref="ReportLineModel.NextPage"/>, not a kind) — plus the STEP placement a later occurrence of a VERTICALLY repeating entry takes (§2023:13.18.38.4 GR12c/GR12d).
/// The names and the meanings are the runtime <c>ReportLineKind</c>'s; the model is what the emitter copies.</summary>
public enum ReportLineKindModel { Absolute, Relative, Step }
