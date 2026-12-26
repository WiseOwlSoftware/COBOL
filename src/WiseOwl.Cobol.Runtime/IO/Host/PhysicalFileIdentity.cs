// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>⛔ WHICH PHYSICAL FILE A HANDLE OR A PATH REACHES, IN THE HOST'S OWN TERMS: the volume and the file's
/// number on it — <c>st_dev</c> and <c>st_ino</c> on Linux, the volume serial number and the 128-bit file id on Windows
/// (<c>FILE_ID_INFO</c>, which ReFS needs: its file ids do not fit the 64-bit index). Two handles reach one physical file exactly
/// when their identities are equal. A path names a file only at the instant it is asked: a file removed or renamed away and
/// another made at the same path is another physical file under the same path, which <see cref="HostFile.PhysicalFileComparer"/>
/// (the path's identity) cannot see. Asked through <see cref="HostFile.IdentityOf"/> and
/// <see cref="HostFile.IdentityAt"/>, never directly.
/// <para>The number of a file that is gone may be given to a new one, so two identities taken at different times name one file
/// only while a handle keeps the first one alive — which a kept handle, or the descriptor of the column lock kept with it, does
/// (DESIGN-runtime-library.md 2.2.1.10).</para></summary>
internal readonly record struct PhysicalFileIdentity(ulong Volume, UInt128 File);
