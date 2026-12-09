// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>A paragraph a procedure-name identified: its pc, the paragraph's identity in the procedure table. The table makes one per
/// paragraph-name it declares, which is the symbol of the name's entry (section 6.7.1, "Step 6b, the entry ids").</summary>
internal sealed record ParagraphDefinition(int Pc);
