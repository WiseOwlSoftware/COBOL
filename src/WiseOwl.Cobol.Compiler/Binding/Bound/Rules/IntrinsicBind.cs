// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>How a catalog row binds: <see cref="Runtime"/> — a runtime body; <see cref="Fold"/> — a
/// compile-time fold; <see cref="Deferred"/> — the renderer's never-hit backstop (P11 drove the backlog to
/// zero and it stays only so an unregistered row fails LOUD).
/// <para>⚠ There is no <c>Unsupported</c> member: every A.4.9 element is implemented (owner decision Q1;
/// DESIGN-locale-facility §12 T1–T7), so the locale rows bind <see cref="Runtime"/>, and an
/// enum case with zero rows is a lookup nobody reads (feedback_a_dead_lookup_is_also_unverified).</para></summary>
public enum IntrinsicBind { Runtime, Fold, Deferred }
