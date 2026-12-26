// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>The special-register kind a <c>dataReference</c> names, or <see cref="None"/> for an ordinary
/// (optionally qualified/subscripted) data-name reference. These registers are runtime-sourced, never a storage
/// place (ISO §2023:8.4.3.14/§2023:8.4.3.15).</summary>
public enum SpecialRegister { None, LinageCounter, LineCounter, PageCounter }
