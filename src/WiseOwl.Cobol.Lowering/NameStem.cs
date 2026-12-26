// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// One stem of the names the lowering numbers (<see cref="NameStems"/>): its spelling, the sequence its number comes from, and the shape of its names,
/// <c>Text</c> + number (+ <c>_</c> + index for each of <see cref="Indices"/>) + <see cref="Suffix"/>. Every name is in the <c>__</c> space no COBOL word can reach
/// (§2023:8.3.2.1: a hyphen or underscore is never the first character of a user-defined word).
/// </summary>
/// <param name="Text">The spelling before the number.</param>
/// <param name="Sequence">The numbering the stem draws from (<see cref="NameAllocator.Ordinal"/>), or <see cref="NameSequence.Bound"/> for a number the bound tree gives.</param>
/// <param name="Indices">How many indices follow the number, each after an underscore: a construct's own count of the variables one number names.</param>
/// <param name="Suffix">The spelling after the number and the indices.</param>
internal sealed record NameStem(string Text, NameSequence Sequence, int Indices = 0, string Suffix = "")
{
    /// <summary>The name of number <paramref name="ordinal"/>.</summary>
    public string At(int ordinal) => Arity(0) + ordinal + Suffix;

    /// <summary>The name of number <paramref name="ordinal"/> and the construct's index <paramref name="index"/>.</summary>
    public string At(int ordinal, int index) => $"{Arity(1)}{ordinal}_{index}{Suffix}";

    /// <summary>The name of number <paramref name="ordinal"/> and the construct's indices <paramref name="first"/> and <paramref name="second"/>.</summary>
    public string At(int ordinal, int first, int second) => $"{Arity(2)}{ordinal}_{first}_{second}{Suffix}";

    private string Arity(int indices) =>
        indices == Indices ? Text : throw new InvalidOperationException($"the stem '{Text}' names a number and {Indices} indices, not {indices}");
}

/// <summary>The numberings of <see cref="NameStems"/>: each is one counter of a <see cref="NameAllocator"/>, separate so that numbering one family of names never moves another's.</summary>
internal enum NameSequence
{
    /// <summary>GO TO … DEPENDING selectors.</summary>
    Depending,
    /// <summary>The evaluated-phrase and stored flags of a statement that triggers a debugging declarative.</summary>
    DebugPhrases,
    /// <summary>ON SIZE ERROR flags.</summary>
    SizeError,
    /// <summary>Checked-store and snapshot temporaries, and a several-receiver statement's sender evaluated once.</summary>
    StoreTemporary,
    /// <summary>READ images and verdicts.</summary>
    ReadImage,
    /// <summary>The exception machinery's locals (the core hook, the EC wrappers, CALL, VALIDATE and the I-O verdicts).</summary>
    Exception,
    /// <summary>PERFORM loops and their labels.</summary>
    Loop,
    /// <summary>SET amount landings and PERFORM VARYING's FROM.</summary>
    SetAmount,
    /// <summary>SEARCH tables and labels.</summary>
    Search,
    /// <summary>CALL activation flags.</summary>
    Call,
    /// <summary>INSPECT images and counts.</summary>
    Inspect,
    /// <summary>Keyed and record I-O statuses and images.</summary>
    Keyed,
    /// <summary>INVOKE arguments and results.</summary>
    Invoke,
    /// <summary>Pointer SET and program and function pointer locals.</summary>
    Pointer,
    /// <summary>SORT and MERGE locals and labels, and the table SORT's.</summary>
    Sort,
    /// <summary>STRING and UNSTRING locals.</summary>
    StringUnstring,
    /// <summary>The parameter of an intrinsic function's table(ALL) binding (<c>IntrinsicArguments.With</c>), numbered in each unit.</summary>
    IntrinsicArguments,
    /// <summary>The label of a data-name-1 search of a variable-length group's OCCURS DEPENDING ON, numbered in each unit.</summary>
    OdoSearch,
    /// <summary>A number the bound tree gives (a statement local's ordinal, an exception PERFORM's id): no allocator numbers it.</summary>
    Bound,
}
