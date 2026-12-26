// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The description of a NUMERIC function's returned-value item, as DISPLAY shows it under
/// <c>--numeric-display decimal</c> (ISO §2023:15.4 puts the returned value in "a temporary elementary data
/// item" and §2023:15.4.1 leaves its characteristics to the implementor, so the rule for implementor-defined behavior adopts the description
/// GnuCOBOL 3.2.0 gives each function's temporary; docs/conformance DOC-A.1-92). One column, so the next function is
/// automatic: <see cref="Value"/> is right for every function whose temporary GnuCOBOL derives from the value alone
/// (<c>DeviceNumber.DeviceFunctionText</c>), and a function that is anything else says so on its row.
/// <c>DocumentedFactsDriftTests</c> records the set of rows that say so.</summary>
public enum FunctionDeviceForm
{
    /// <summary>The temporary is described by the returned value alone (<c>cob_alloc_field</c>): ordinary integer and
    /// numeric functions, the default.</summary>
    Value,
    /// <summary>The returned value is the content of an argument (§2023:15.7.1 ABS, §2023:15.59.4 RV1 MAX, §2023:15.63.4 RV1 MIN,
    /// §2023:15.61 MEDIAN, §2023:15.60 MEAN of one argument), so the temporary is a copy of that argument's item
    /// (<c>FunctionValueField</c>); a MEAN of several arguments is a computed value (<see cref="Value"/>).</summary>
    Argument,
    /// <summary>The temporary is an UNSIGNED DISPLAY item of exactly <see cref="IntrinsicSig.DeviceDigits"/> digit
    /// positions (DATE-OF-INTEGER, DAY-OF-INTEGER).</summary>
    FixedDigits,
    /// <summary>The call folds at bind time into a numeric literal (LENGTH, BYTE-LENGTH of a fixed item - the two folds
    /// GnuCOBOL makes too), which DISPLAY shows as written; an unfolded call (a run-time length) is <see cref="Value"/>.</summary>
    Literal,
}
