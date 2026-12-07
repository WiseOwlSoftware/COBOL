// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// THE SURFACE READER MEETS EVERY KIND OF PUBLIC TYPE (kb/Work PB6861): <see cref="CilSurface.Of"/> was written against the witnesses' images, none of which declares an interface, and an
/// interface's base-type handle is nil, which reads as a type definition of row 0 and threw <c>BadImageFormatException</c> from the metadata reader. The census read the first interface
/// of the oracle population (an object-oriented program) and recorded the C# image as a crash.
/// </summary>
public sealed class CilSurfaceTests
{
    /// <summary>An assembly with a public interface (ILVerify's <c>IResolver</c>) reads, and the interface is listed with no base.</summary>
    [Fact]
    public void AnInterface_IsListedWithNoBase()
    {
        IReadOnlyList<string> surface = CilSurface.Of(typeof(ILVerify.IResolver).Assembly.Location);
        string line = Assert.Single(surface, l => l.StartsWith("type ILVerify.IResolver ", StringComparison.Ordinal));
        Assert.EndsWith(" : ", line, StringComparison.Ordinal);
        Assert.Contains(surface, l => l.Contains("ILVerify.IResolver::ResolveAssembly", StringComparison.Ordinal));
    }
}
