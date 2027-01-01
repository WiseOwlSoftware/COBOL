// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The state of a file connector at the last COMMIT, which a ROLLBACK restores.
/// §2023:14.9.36.4 GR3: <i>"All files and data-items referenced in active APPLY COMMIT clauses are restored to the state they were in
/// at the execution of the last COMMIT statement or the start of the run unit if no COMMIT statements had previously been
/// executed. This includes the setting of all file and record locks on those files."</i> Whether the file is open, in which mode and
/// with which sharing is that state: §2023:9.1.15 releases the file lock of a file opened since, and a file closed since is open again.
/// Taken when the connector comes under commit control (<c>TransactionCoordinator.RegisterCommitControl</c>) and at every COMMIT.
/// </summary>
/// <param name="ClosedWithLock">A CLOSE WITH LOCK had locked the connector (§2023:14.9.6.4 GR3, symbol d).</param>
/// <param name="Open">The OPEN that stood, or null when the file was not open.</param>
internal sealed record CommittedState(bool ClosedWithLock, CommittedOpen? Open);

/// <summary>The OPEN of a file connector that stood at the last COMMIT (<see cref="CommittedState"/>).</summary>
/// <param name="Number">The OPEN itself (<see cref="FileConnector.OpenNumber"/>): a connector whose number is another was closed and
/// opened again since, which the ROLLBACK undoes.</param>
/// <param name="Named">The path that the ASSIGN clause named (an ASSIGN USING may have named another since).</param>
/// <param name="HostPath">The physical file it was associated with, to which that path led.</param>
/// <param name="Mode">Its open mode.</param>
/// <param name="Sharing">The sharing mode in effect, the OPEN's SHARING phrase and the implementor's default included.</param>
/// <param name="NotPresent">An OPTIONAL file opened INPUT was not there (§2023:14.9.27.4 GR13).</param>
/// <param name="LastReadUnsuccessful">The next sequential READ is '46' (§2023:9.1.13.7 GR6).</param>
/// <param name="Organization">What the organization keeps beside them.</param>
internal sealed record CommittedOpen(long Number, string Named, string HostPath, FileOpenMode Mode, FileSharing Sharing, bool NotPresent,
    bool LastReadUnsuccessful, OrganizationState Organization);

/// <summary>What an organization's connector keeps of an OPEN for a ROLLBACK: its file position indicator (§2023:9.1.11) and where its
/// next WRITE goes. Each connector declares and reads its own.</summary>
internal abstract record OrganizationState;
