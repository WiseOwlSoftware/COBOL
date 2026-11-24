// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Binding.Model;

/// <summary>The compile-time clock of a compilation, a model fact the backend reads to bake WHEN-COMPILED and the listing
/// reads for its heading; it lives below the procedure binders so code generation names none of them (kb/Work PB2406;
/// DESIGN-architecture-review §8.1).</summary>
internal static class CompilationClock
{
    /// <summary>The injectable compile-time clock for WHEN-COMPILED (§2023:15.99.3 RV2 — the COMPILATION timestamp;
    /// deep-dive D6). One capture per COMPILATION (kb/Work PB120), shared by every unit of that compilation, which
    /// the backend bakes into the generated source as a string constant. Never INVOKED directly: the one read is
    /// <c>CompilationInputs.ReadCompilationTime</c> (ProgramEmitter), which records that the compilation's output
    /// depends on the clock (kb/Work PB985).</summary>
    internal static Func<DateTimeOffset> CompileClock { get; set; } = () => DateTimeOffset.Now;   // recorded at its call site: CompilationInputs.ReadCompilationTime
}
