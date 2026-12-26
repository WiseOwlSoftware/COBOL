// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

/// <summary>The COMPUTE of a transfer under EC-SIZE-TRUNCATION checking (§2023:14.7.5): a value the receiving item cannot hold
/// leaves that item unchanged and is recorded, and the ACCEPT raises the condition when its transfers are done.</summary>
/// <param name="Steps">The statements of <see cref="ScreenStore.Steps"/> with the size error of the COMPUTE taken by its own ON SIZE
/// ERROR phrase, so they raise no size error condition. The first sets <paramref name="SizeError"/> to 0.</param>
/// <param name="SizeError">The temporary that is 0 after <paramref name="Steps"/> when the value was stored, and 1 after a size error.</param>
public sealed record ScreenSizeChecked(IReadOnlyList<BoundStatement> Steps, Place SizeError);
