// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The deferred declaration verdict <see cref="DataItem.Pending"/> carries between entry bind and the
/// <c>DescriptionInheritance.UsageInheritanceWalk</c> adjudication (P5.11c — the explicit discriminant replacing the former
/// reference-identity sentinel PicInfos <c>NationalUsagePending</c>/<c>BitUsagePending</c>/<c>RecoveryItem</c>).</summary>
public enum PicPending
{
    /// <summary>No deferred adjudication.</summary>
    None,
    /// <summary>A PICTURE-less <c>USAGE NATIONAL</c> entry (ISO §2023:13.18.60.3 SR12 / §2023:13.18.60.4 GR1).</summary>
    NationalUsage,
    /// <summary>A PICTURE-less <c>USAGE BIT</c> entry (ISO §2023:13.18.60.3 SR5 / §2023:13.18.60.4 GR1).</summary>
    BitUsage,
}
