// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// Whose programs a compilation is for (the CLI's <c>--compat</c>, spelled by <see cref="ClosedSetOption{TEnum}"/>). A mode accepts what
/// <see cref="Acceptance.Permissive"/> does and sets how data is stored where the standard leaves that to the implementor, which is why it is an
/// option of its own: the data files of the other compiler are read as it wrote them.
/// </summary>
public enum CompatibilityMode
{
    /// <summary>Wise Owl COBOL's own representation of data. The default.</summary>
    None,

    /// <summary>GnuCOBOL: the sign of a signed item of usage DISPLAY is stored as GnuCOBOL 3.2 stores it (<c>--sign-encoding ascii</c>) unless the
    /// option says otherwise.</summary>
    GnuCobol,
}
