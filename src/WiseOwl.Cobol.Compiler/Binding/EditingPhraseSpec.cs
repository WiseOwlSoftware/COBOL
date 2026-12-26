// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>A parsed PICTURE EDITING phrase (ISO §2023:13.18.40.2 Format 1, COBOL-2023) handed to
/// <see cref="PictureAnalyzer.Analyze"/>: the DECODED editing character-1 text and its DECODED literal(s).
/// <see cref="IsForForm"/> distinguishes the sign-control FOR form (<see cref="Neg"/>/<see cref="Pos"/>, either
/// side null when unspecified per SR12c) from the simple-insertion IS form (<see cref="Simple"/>).</summary>
public sealed record EditingPhraseSpec(string Char1Text, EditLiteral? Simple, EditLiteral? Neg, EditLiteral? Pos,
    bool IsForForm);
