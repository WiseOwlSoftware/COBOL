// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>⛔ ONE STATEMENT'S HOLD ON A KEYED STORE that another run unit may write (kb/Work PB2660) — returned by
/// <see cref="FileConnector.BeginStatement"/> and inert (<c>default</c>) for every connector that cannot meet such a
/// writer. <c>FileRegistry</c> opens one around each governed record statement (<c>using</c>), and its disposal ends the
/// statement; a RETRY wait lets the mutex go through <see cref="FileConnector.WaitOutsideStatement"/>. It carries no
/// completion step: the verb inside it wrote its pages and page 2 before it answered (2.2.1.7; kb/Work PB3333, PB3335).</summary>
internal readonly struct StoreStatement : IDisposable
{
    private readonly KeyedConnector? _owner;

    internal StoreStatement(KeyedConnector owner) => _owner = owner;

    /// <summary>Leave the statement (the outermost leave gives the mutex back).</summary>
    public void Dispose() => _owner?.EndStatement();
}
