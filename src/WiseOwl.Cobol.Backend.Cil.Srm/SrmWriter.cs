// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>The writer seam over System.Reflection.Metadata's <c>MetadataBuilder</c> (kb/Work PB6834;
/// DESIGN-backend-abstraction section 3.5).</summary>
public sealed class SrmWriter : IIlWriter
{
    /// <inheritdoc/>
    public void Write(IlModule module, Stream pe, Stream? pdb, IlWriteOptions options) =>
        throw new NotImplementedException("kb/Work PB6834 package P1 writes this");
}
