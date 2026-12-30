// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

// The architecture review's behavior-neutrality oracle: every case and its compile live in
// WiseOwl.Cobol.Tests.Conformance.ArchOracle; this process only runs it outside xunit. scripts/arch/capture_oracle.py is
// the caller.
return WiseOwl.Cobol.Tests.Conformance.ArchOracle.Run(args, Console.Out, Console.Error);
