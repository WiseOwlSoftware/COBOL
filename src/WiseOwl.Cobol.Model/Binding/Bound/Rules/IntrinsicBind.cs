// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>How a catalog row binds: <see cref="Runtime"/>, a runtime body; <see cref="Fold"/>, a
/// compile-time fold; <see cref="Deferred"/>, the renderer's backstop, kept so that an unimplemented row fails
/// loud.
/// <para>There is no <c>Unsupported</c> member: every A.4.9 element is implemented,
/// so the locale rows bind <see cref="Runtime"/>.</para></summary>
public enum IntrinsicBind { Runtime, Fold, Deferred }
