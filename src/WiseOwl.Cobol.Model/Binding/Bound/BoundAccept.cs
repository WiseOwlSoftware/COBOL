// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// The ACCEPT bound nodes, made by Verbs/AcceptDisplayBinder.

/// <summary><c>ACCEPT identifier [FROM source]</c> (ISO §2023:14.9.1). <see cref="AcceptKind.Device"/> is Format 1,
/// the hardware-device transfer (a plain <c>ACCEPT</c>, GR5, or <c>FROM mnemonic-name</c> resolved through the
/// SPECIAL-NAMES device registry, §2023:12.3.7.2): data replaces the receiver's content, stored aligned left,
/// with additional transfers requested / excess ignored by size (GR1-GR4, explicitly not the MOVE rules). Every
/// other kind is Format 2: a temporal source read from the system clock as a conceptual unsigned integer item of
/// usage DISPLAY and transferred by the MOVE rules (GR6), of conceptual width 6/8/5/7/8/1 (GR7-GR12).</summary>
public sealed record BoundAccept(Place Target, AcceptKind Kind) : BoundStatement
{
    /// <summary>True when the ACCEPT was written with the explicit END-ACCEPT scope terminator (ISO §2023:14.9.1
    /// general formats, COBOL-2002; the 1985 ACCEPT has none). The terminator has no semantic effect, so only its
    /// presence is recorded. The edition gate (EndAccept2002, <c>ProcedureConstructGate</c>) tests the parse tree.</summary>
    public bool HasEndTerminator { get; init; }

    /// <summary>The name of the variable, for <see cref="AcceptKind.EnvironmentVariable"/> only.</summary>
    public BoundOperand? Variable { get; init; }

    /// <summary>The ON EXCEPTION statements of an environment or command-line source, run when it has no value to give (null: no phrase).</summary>
    public IReadOnlyList<BoundStatement>? OnException { get; init; }

    /// <summary>The NOT ON EXCEPTION statements of an environment or command-line source (null: no phrase).</summary>
    public IReadOnlyList<BoundStatement>? NotOnException { get; init; }

    /// <summary>Format 2 only: the §2023:14.9.1.4 GR7-GR12 conceptual data item ("an unsigned elementary integer data
    /// item of usage display" of <see cref="AcceptKinds.ConceptualDigits"/> digits) which the clock reading fills
    /// once. An environment or command-line source has one as well: the argument count's integer, or an alphanumeric item of the value's own length. Null for a
    /// device that is a stream.</summary>
    public Place? Conceptual { get; init; }

    /// <summary>Format 2 only: GR6's transfer "according to the rules for the MOVE statement", bound by
    /// <c>MoveBinder.BindMoveOf</c> (<see cref="ImplicitMovePhrase.AcceptTemporal"/>) from <see cref="Conceptual"/>
    /// to <see cref="Target"/> and rendered by the MOVE emitter, never by an ACCEPT-local copy of the MOVE
    /// rules. Null for format 1, whose GR1-GR4 transfer is explicitly not a MOVE.</summary>
    public BoundMove? Store { get; init; }
}

/// <summary><c>ACCEPT OMITTED</c> (GnuCOBOL, <c>ExtensionIds.AcceptOmitted</c>): the next line of the standard input is read and discarded, so the
/// run unit waits until its operator presses the Enter key.</summary>
public sealed record BoundAcceptOmitted : BoundStatement;

/// <summary>The §2023:14.9.1.4 GR7-GR12 facts about each temporal source, written once.</summary>
public static class AcceptKinds
{
    /// <summary>The conceptual item's length in digits: DATE 6 (GR7), DATE YYYYMMDD 8 (GR8), DAY 5 (GR9),
    /// DAY YYYYDDD 7 (GR10), TIME 8 (GR11), DAY-OF-WEEK 1 (GR12). The device source has no conceptual item.</summary>
    public static int ConceptualDigits(this AcceptKind kind) => kind switch
    {
        AcceptKind.Date => 6,
        AcceptKind.DateYYYYMMDD => 8,
        AcceptKind.Day => 5,
        AcceptKind.DayYYYYDDD => 7,
        AcceptKind.Time => 8,
        AcceptKind.DayOfWeek => 1,
        AcceptKind.ArgumentNumber => WiseOwl.Cobol.Runtime.IO.HostEnvironment.ArgumentCountDigits,
        _ => throw new ArgumentOutOfRangeException(nameof(kind), kind, "the device source has no conceptual item"),
    };
}

/// <summary>The data source of an ACCEPT (ISO §2023:14.9.1): the Format 1 device, or one of the Format 2 temporal
/// sources, DATE (YYMMDD, GR7), DATE YYYYMMDD (GR8, 2002+), DAY (YYDDD, GR9), DAY YYYYDDD (GR10, 2002+),
/// TIME (HHMMSScc, GR11), DAY-OF-WEEK (1=Monday…7=Sunday, GR12), or a value of the environment or the command line: the Format 1 devices that are no stream
/// (<c>HostEnvironment</c>) and the variable ACCEPT FROM ENVIRONMENT names (a nonstandard extension).</summary>
public enum AcceptKind
{
    Device, Date, DateYYYYMMDD, Day, DayYYYYDDD, DayOfWeek, Time,
    EnvironmentVariable, EnvironmentValue, CommandLine, ArgumentNumber, ArgumentValue,
}
