// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The run unit's last exception status (ISO/IEC 1989:2023 §2023:14.6.13.1.1: "a last exception status exists for the entire run unit … set to
/// indicate the last level-3 exception condition that was raised"), with the information of that condition which the EXCEPTION-FILE,
/// EXCEPTION-LOCATION, EXCEPTION-STATEMENT and EXCEPTION-STATUS functions and EXCEPTION-OBJECT read (§2023:15.28, §2023:15.30, §2023:15.32,
/// §2023:15.33, §2023:8.4.3.6). It is a record and decides nothing: <see cref="ExceptionEngine"/> writes it when a condition or an object is raised
/// and when the status is set to OFF.
/// </summary>
[GeneratedCodeCallable]
public sealed class LastExceptionStatus
{
    /// <summary>§2023:15.33.3 RV1's literal EXCEPTION-STATUS value when the last exception is an exception
    /// OBJECT, the value <see cref="Name"/> then has (not a catalog exception-name; ExceptionCatalog.TryGet fails on it
    /// by design, and the EXCEPTION-* functions degrade correctly: not an IO name → "00", no location →
    /// spaces).</summary>
    public const string ObjectSentinel = "EXCEPTION-OBJECT";

    /// <summary>The last raised level-3 exception-name (uppercase), or null when no exception condition exists.</summary>
    public string? Name { get; private set; }

    /// <summary>Whether the last raised exception condition is fatal (Table 13 category; EC-*-IMP ⇒ fatal here).</summary>
    public bool IsFatal { get; private set; }

    /// <summary>The file-connector key associated with the last EC-I-O exception (null for non-I-O conditions
    /// and for an EC-I-O whose exception-name a RAISE, EXIT RAISING or GOBACK RAISING statement specifies, §2023:15.28.4 RV1b).</summary>
    public string? File { get; private set; }

    /// <summary>The file connector key the last exception condition is associated with, or the empty string when it is associated with
    /// none: the selectors' file operand (§2023:14.9.49.4 GR3c and d, "the exception condition is associated with file-name-2").</summary>
    [GeneratedCodeCallable]
    public string AssociatedFile() => File ?? "";

    /// <summary>The two-character I-O status associated with the last EC-I-O exception (§2023:15.28.4 RV1c).</summary>
    public string? IoStatus { get; private set; }

    /// <summary>The §2023:15.30.3 RV2 location string ("element; paragraph[ OF section]; line-id"), captured only when
    /// the enabling TURN directive carried WITH LOCATION (§2023:7.3.25.4 GR7; the implementor choice of §2023:15.30.3 RV1 is
    /// no information without LOCATION).</summary>
    public string? Location { get; private set; }

    /// <summary>The uppercase statement name that raised the last exception (§2023:15.32.3 RV2), captured only WITH
    /// LOCATION (r1 otherwise).</summary>
    [GeneratedCodeCallable]
    public string? Statement { get; private set; }

    /// <summary>EXCEPTION-OBJECT (§2023:8.4.3.6), the run unit's one predefined object reference (GR2):
    /// references the current exception object, null when none (GR1). Implicitly UNIVERSAL (§2023:8.4.3.6.3 SR2):
    /// typed <see cref="CobolObject"/>, as a universal object reference is. Set by RAISE identifier-1, by
    /// the GR1b2 activator-side pickup, and (GR15) it already holds the object when an F4 declarative
    /// enters; nulled by every named raise (§2023:14.9.29.4 GR1): one that is raised, i.e. whose checking is
    /// enabled (§2023:14.6.13.1.1; an un-raised RAISE nulls nothing).</summary>
    [GeneratedCodeCallable]
    public CobolObject? ExceptionObject { get; private set; }

    /// <summary>The status indicates the named condition; EXCEPTION-OBJECT is null (§2023:14.9.29.4 GR1).</summary>
    internal void Record(string name, bool fatal, string? statement, string? location)
    {
        Clear();
        Name = name;
        IsFatal = fatal;
        Statement = statement;
        Location = location;
    }

    /// <summary>The condition just recorded is an EC-I-O one of <paramref name="file"/> (§2023:15.28.4 RV1c).</summary>
    internal void Associate(string file, string ioStatus)
    {
        File = file;
        IoStatus = ioStatus;
    }

    /// <summary>The status indicates an exception object (§2023:14.6.13.1.5), which is never fatal by itself (§2023:14.9.29.4 GR2).</summary>
    internal void Record(CobolObject? obj)
    {
        Clear();
        Name = ObjectSentinel;
        ExceptionObject = obj;
    }

    /// <summary>The status indicates that no exception condition exists.</summary>
    internal void Clear()
    {
        Name = null;
        IsFatal = false;
        File = null;
        IoStatus = null;
        Statement = null;
        Location = null;
        ExceptionObject = null;
    }
}
