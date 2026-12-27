// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>The C# the printer writes for an item's <c>NumProfile</c> node (<see cref="NumProfileTree"/>), which a test reads in place of a text form of the profile.</summary>
internal static class NumProfileText
{
    /// <summary>The printed profile of <paramref name="pic"/> under <paramref name="signEncoding"/>.</summary>
    public static string Of(PicInfo pic, SignEncoding signEncoding) => CSharpExprPrinter.OutsideAnyType.Print(NumProfileTree.Of(pic, signEncoding));
}
