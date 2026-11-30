// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Procedure;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>Where a procedure-name reference is written: the METHOD whose body holds it (null outside every method) and the SECTION
/// that contains it (null for a reference in no section). The two scope the §2023:8.4.2.2 resolution: a method's procedure-names are
/// its own (§2023:8.4.6.1 over the method's own source element), and the containing section is what §2023:8.4.2.2.1 SR6 is
/// measured against. The caller states it because the debug subjects of USE FOR DEBUGGING are resolved after collection, when no
/// ambient cursor stands where the reference was written.</summary>
internal readonly record struct ProcedureSite(OoMethodScope? Method, SectionInfo? Section);
