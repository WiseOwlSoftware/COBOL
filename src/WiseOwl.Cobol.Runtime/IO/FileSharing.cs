// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>The file-sharing mode of a connector (ISO/IEC 1989:2023 §2023:9.1.15; the SHARING clause §2023:12.4.5.15 / the
/// OPEN SHARING phrase §2023:14.9.27). Governs whether OTHER connectors may open the same physical file (§2023:14.9.27.4
/// <see cref="Table19"/> → status '61'). These three members are the whole of what §2023:9.1.15 specifies (<i>"The
/// sharing with no other mode …"</i>, <i>"The sharing with read only mode …"</i>, <i>"The sharing with all other
/// mode …"</i>) so there is deliberately no fourth "default" member: a connector that writes neither a SHARING
/// clause nor an OPEN SHARING phrase is given the implementor default of its open mode, itself one of the three
/// (INPUT is READ ONLY, every other mode NO OTHER; see <see cref="SharingPolicy.ImplementorDefaultSharing"/>). Every connector
/// takes part in the Table-19 arbitration whatever it declared.</summary>
[GeneratedCodeCallable]
public enum FileSharing
{
    /// <summary>SHARING WITH NO OTHER: exclusive; no other connector may open the file (record locks ignored, GR3).</summary>
    NoOther,
    /// <summary>SHARING WITH READ ONLY: other connectors may open only for INPUT.</summary>
    ReadOnly,
    /// <summary>SHARING WITH ALL OTHER: other connectors may open in any mode (record locking is then observable).</summary>
    AllOther,
}
