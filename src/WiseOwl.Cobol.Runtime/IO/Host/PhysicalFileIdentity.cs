// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>Which physical file a handle or a path reaches, in the host's own terms: the volume and the file's
/// number on it, <c>st_dev</c> and <c>st_ino</c> on Linux, the volume serial number and the 128-bit file id on Windows
/// (<c>FILE_ID_INFO</c>, which ReFS needs: its file ids do not fit the 64-bit index). Two handles reach one physical file exactly
/// when their identities are equal. A path names a file only at the instant it is asked: a file removed or renamed away and
/// another made at the same path is another physical file under the same path, which <see cref="HostFile.PhysicalFileComparer"/>
/// (the path's identity) cannot see. Asked through <see cref="HostFile.IdentityOf"/> and
/// <see cref="HostFile.IdentityAt"/>, never directly.
/// <para>The number of a file that is gone may be given to a new one, so two identities taken at different times name one file
/// only while a handle keeps the first one alive, which a kept handle, or the descriptor of the column lock kept with it, does.
/// </para></summary>
/// <param name="Volume">The volume.</param>
/// <param name="File">The file's number on it.</param>
/// <param name="Birth">When the file was made, in ticks of 100 ns (UTC), or 0 where the host does not tell. Linux gives the number of a removed file to the next one made, and this tells
/// the two apart. The numbers of Windows are not used again, and it stays 0 there.</param>
internal readonly record struct PhysicalFileIdentity(ulong Volume, UInt128 File, long Birth = 0)
{
    /// <summary>Whether both name one file: the birth counts where both have one.</summary>
    public bool Equals(PhysicalFileIdentity other) => Volume == other.Volume && File == other.File && (Birth == other.Birth || Birth == 0 || other.Birth == 0);

    /// <summary>An order in which every process puts files the same way, by whatever names it knows them; those without an identity come first, all alike.</summary>
    internal static int Order(PhysicalFileIdentity? one, PhysicalFileIdentity? other) =>
        one is not { } a ? other is null ? 0 : -1
        : other is not { } b ? 1
        : a.Volume != b.Volume ? a.Volume.CompareTo(b.Volume) : a.File.CompareTo(b.File);

    /// <inheritdoc/>
    public override int GetHashCode() => HashCode.Combine(Volume, File);
}
