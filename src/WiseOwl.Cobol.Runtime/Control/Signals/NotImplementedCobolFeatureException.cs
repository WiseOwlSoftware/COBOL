// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control.Signals;

/// <summary>
/// Raised at run time when a generated program reaches a COBOL construct the compiler bound but could not yet
/// translate. This is the runtime half of Wise Owl COBOL's loud-failure invariant: an
/// unsupported construct emits a guarded call that throws here, never a silent <c>// TODO</c> no-op that would let
/// a program run <i>silently wrong</i>.
/// </summary>
/// <param name="feature">The name of the construct, for the message.</param>
public sealed class NotImplementedCobolFeatureException(string feature)
    : Exception("Wise Owl COBOL: a COBOL feature that is not yet implemented was reached at run time: " + feature)
{
}
