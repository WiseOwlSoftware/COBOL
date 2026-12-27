// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control.Signals;

/// <summary>The statement that leaves a WHEN, WHEN OTHER or WHEN COMMON phrase of an exception-checking PERFORM
/// (<see cref="HandlerExitSignal.Exit"/>), and so where the owning PERFORM sends control.</summary>
[GeneratedCodeCallable]
public enum HandlerExit
{
    /// <summary>EXIT PERFORM: the implicit CONTINUE before FINALLY (§2023:14.9.14.4 GR4, §2023:14.9.28.4 GR16).</summary>
    Perform,

    /// <summary>EXIT PARAGRAPH: the end of the paragraph that contains the PERFORM (§2023:14.9.14.4 GR6).</summary>
    Paragraph,

    /// <summary>EXIT SECTION: the end of the section that contains the PERFORM (§2023:14.9.14.4 GR7).</summary>
    Section,
}

/// <summary>
/// The control-unwind signal of a WHEN, WHEN OTHER or WHEN COMMON phrase (imperative-statement-2, -3, -4) of a
/// Format-3 (exception-checking) PERFORM that ends in EXIT PERFORM, EXIT PARAGRAPH or EXIT SECTION
/// (ISO/IEC 1989:2023 §2023:14.9.14.4 GR4, GR6, GR7). The emitter runs such a phrase as a
/// synthetic pc-range via a nested <c>__Dispatch</c> reached across the C# call boundary of <c>__RunUse</c> → matcher →
/// <c>__EcPerform</c>, so the phrase cannot <c>goto</c> a label of the paragraph the PERFORM is written in, and its own
/// pc is no paragraph of the program. It throws this signal, which unwinds the nested dispatcher frames back to the
/// owning PERFORM's boundary, where <c>catch (HandlerExitSignal … when (Id == n &amp;&amp; Exit == …))</c> performs the
/// transfer in the context the PERFORM is written in: that boundary, itself in an outer PERFORM's phrase, signals the
/// outer one in turn. <see cref="Id"/> disambiguates nested Format-3 PERFORMs. It is the sanctioned sibling of
/// <see cref="ResumeSignal"/>/<c>StopRun</c>/<c>ProgramReturn</c> (the exception-as-control family) not a second
/// dispatch mechanism. In imperative-statement-1 the same statements are plain transfers, never this signal.
/// </summary>
/// <param name="id">The number of the PERFORM statement in its element, by which its landing knows the signal.</param>
/// <param name="exit">Which EXIT statement ended the phrase.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class HandlerExitSignal(int id, HandlerExit exit) : Exception
{
    /// <summary>The <c>PerformId</c> of the owning Format-3 PERFORM whose boundary catches this signal.</summary>
    [GeneratedCodeCallable]
    public int Id { get; } = id;

    /// <summary>The statement that left the phrase.</summary>
    [GeneratedCodeCallable]
    public HandlerExit Exit { get; } = exit;
}
