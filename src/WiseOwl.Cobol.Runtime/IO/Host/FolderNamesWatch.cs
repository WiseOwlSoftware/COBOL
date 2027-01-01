// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.Versioning;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// Counts how often folders were made, removed or renamed in one folder of this computer, for whoever would else ask the host again and again whether one is there: on Windows that question goes
/// through the whole path (17 µs on NTFS, 3 on ReFS), and the count costs 0.2.
/// <para>There is one for each folder and process, whoever asks. It is a count and not the host's signal, because arming the signal again takes it away, and each asker has to learn of the change.</para>
/// <para>Of NTFS and ReFS volumes of this computer only. The host signals no change of a network volume at a known time, and other file systems have not been measured.</para>
/// </summary>
[SupportedOSPlatform("windows")]
internal sealed class FolderNamesWatch : IDisposable
{
    private static readonly Dictionary<string, FolderNamesWatch> _all = new(StringComparer.Ordinal);   // a folder can tell upper from lower case; two watches of one do no harm

    private readonly string _folder;
    private readonly ChangeNotificationHandle _notification;
    private int _users = 1;
    private long _count;
    private bool _isBroken;

    private FolderNamesWatch(string folder, ChangeNotificationHandle notification) => (_folder, _notification) = (folder, notification);

    /// <summary>The watch of <paramref name="folder"/>, a full path; null where the host has none to give. Each answer is disposed once.</summary>
    internal static FolderNamesWatch? Of(string folder)
    {
        lock (_all)
        {
            if (_all.TryGetValue(folder, out var known))
            {
                known._users++;
                return known;
            }
            if (!IsMeasured(folder)) return null;
            var notification = Kernel32.FindFirstChangeNotification(folder, watchSubtree: false, Kernel32.FileNotifyChangeDirName);
            if (notification.IsInvalid)
            {
                notification.Dispose();
                return null;
            }
            return _all[folder] = new(folder, notification);
        }
    }

    /// <summary>The number of changes so far; null when the host does not tell any more. The notification is armed again before this answers, so whoever looks at the folder afterwards misses
    /// nothing: a change that comes later is counted the next time.</summary>
    internal long? Count()
    {
        lock (_notification)
        {
            while (!_isBroken)
            {
                uint answer = Kernel32.WaitForSingleObject(_notification, milliseconds: 0);
                if (answer == Kernel32.WaitTimeout) return _count;
                _count++;
                _isBroken = answer != Kernel32.WaitObject0 || !Kernel32.FindNextChangeNotification(_notification);
            }
            return null;
        }
    }

    /// <summary>How many folders are watched.</summary>
    internal static int Watched
    {
        get { lock (_all) return _all.Count; }
    }

    private static bool IsMeasured(string folder)
    {
        using var handle = Kernel32.CreateFile(folder, access: 0, share: 7, IntPtr.Zero, disposition: 3, Kernel32.FileFlagBackupSemantics, IntPtr.Zero);   // every share, OPEN_EXISTING
        return !handle.IsInvalid
            && NtDll.NtQueryVolumeInformationFile(handle, out _, out NtDll.FsDeviceInformation device, NtDll.FsDeviceInformationBytes, NtDll.FileFsDeviceInformation) == 0
            && (device.Characteristics & NtDll.FileRemoteDevice) == 0
            && WindowsFileSizeLimit.Volume(handle) is { FileSystem: "NTFS" or "ReFS" };
    }

    /// <inheritdoc/>
    public void Dispose()
    {
        lock (_all)
        {
            if (--_users > 0) return;
            _all.Remove(_folder);
        }
        _notification.Dispose();
    }
}
