// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>The activation facts the exception engine reads (kb/Work PB2743, PB6294): the activation now executing, the one
/// that activated it, and the running activation's own <see cref="ActivationContext"/>. A staged RAISING condition names its
/// ACTIVATING activation and a pickup takes it only in that activation (kb/Work PB892), a Format-3 PERFORM frame records the
/// activation it runs in, and a runtime raise site selects the running activation's declaratives. The run unit's one
/// activation record (<c>ModuleStack</c>, in the control layer above) implements it, so the engine never names the
/// control layer.</summary>
public interface IActivationIdentity
{
    /// <summary>The identity of the activation now executing; 0 when none is.</summary>
    long CurrentActivation { get; }

    /// <summary>The identity of the activation that activated the one now executing; -1 when there is none.</summary>
    long ActivatingActivation { get; }

    /// <summary>The running activation's context: its frame's, or the root's outside every activation. Setting it replaces the
    /// running activation's context only; the frame's pop restores the activator's.</summary>
    ActivationContext Running { get; set; }
}
