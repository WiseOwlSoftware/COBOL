// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The rule that admits the limits of an implementation, as each edition prints it.</summary>
internal static class ImplementationLimits
{
    /// <summary>⛔ THE RULE THAT ADMITS AN IMPLEMENTATION'S LIMITS, quoted from <paramref name="edition"/>'s text: every report of a limit no pass over the source can place
    /// ends with it (<c>CheckStorageLimitsPass</c>, and the back ends' limits on a program's text, COBOL9740, and on the members of its class, COBOL9741).</summary>
    internal static string LimitsOfAnImplementationIn(WiseOwl.Cobol.Editions.EditionInfo edition) =>
        edition.Cite(LimitsOfAnImplementation1985, LimitsOfAnImplementation, y2002: LimitsOfAnImplementation2002, y2014: LimitsOfAnImplementation2014);

    /// <summary>The rule that admits an implementation's limits, as the message quotes it in the edition in force (kb/Work PB4950).</summary>
    internal const string LimitsOfAnImplementation1985 =
        "§1985:I.1.7: \"It is recognized that these limits will vary from one implementation of Standard COBOL to another and may "
        + "prevent the successful translation of some programs that meet the requirements of Standard COBOL\"";

    internal const string LimitsOfAnImplementation =
        "ISO §2023:4.5: \"Translation may be unsuccessful due to factors other than lack of conformance of a compilation group\" "
        + "— the limits of an implementation";

    /// <summary><see cref="LimitsOfAnImplementation"/>'s sentence, which 2002 and 2014 print in their clause 3.</summary>
    internal const string LimitsOfAnImplementation2002 =
        "ISO §2002:3.4: \"Translation may be unsuccessful due to factors other than lack of conformance of a compilation group\" "
        + "— the limits of an implementation",
        LimitsOfAnImplementation2014 =
        "ISO §2014:3.5: \"Translation may be unsuccessful due to factors other than lack of conformance of a compilation group\" "
        + "— the limits of an implementation";
}
