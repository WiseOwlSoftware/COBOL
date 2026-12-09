// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace WiseOwl.Cobol.Runtime.Mcs;

/// <summary>
/// ⛔ THE ONE READER OF <c>mcs.json</c>, the user's definitions in the MCS directory (docs/rearchitecture/DESIGN-communication-facility.md §6 "Seeding";
/// DESIGN-message-control.md §0 Q3, Q8; kb/Work PB6553). Both messaging facilities read the one file through here, so the two halves of it never disagree about
/// whether it is usable: the communication facility (<c>MessageStore.OpenAt</c>) reads its <c>queues</c>, <c>sources</c>, <c>destinations</c> and
/// <c>terminals</c>, and the message control peer (<c>ServerDefinitions.Read</c>) its <c>servers</c>. The file's text is UTF-8 or the encoding its byte order mark
/// names, and is JSON whose comments are skipped and whose objects name no member twice; its top level is an object.
/// </summary>
internal static class McsDefinitionsFile
{
    /// <summary>The definition file's name in the MCS directory.</summary>
    internal const string FileName = "mcs.json";

    private static readonly JsonDocumentOptions Options = new() { CommentHandling = JsonCommentHandling.Skip, AllowDuplicateProperties = false };

    /// <summary>The definition file of the MCS directory <paramref name="mcsDirectory"/>: null when the file (or the directory) is absent; otherwise its parsed
    /// top level and its bytes, from which a store takes the definitions' hash. A file the host refuses throws what the file system throws (an
    /// <see cref="IOException"/> or an <see cref="UnauthorizedAccessException"/>); a file that is not JSON, whose object names a member twice, or whose top level is not an object, is an
    /// <see cref="IOException"/> that names the file.</summary>
    internal static McsDefinitions? Read(string mcsDirectory)
    {
        string path = Path.Combine(mcsDirectory, FileName);
        byte[] bytes;
        try { bytes = File.ReadAllBytes(path); }
        catch (Exception e) when (e is FileNotFoundException or DirectoryNotFoundException) { return null; }
        try
        {
            using var reader = new StreamReader(new MemoryStream(bytes), Encoding.UTF8, detectEncodingFromByteOrderMarks: true);
            if (JsonNode.Parse(reader.ReadToEnd(), nodeOptions: null, Options) is not JsonObject root)
                throw new FormatException("the top level is not an object");
            return new McsDefinitions(path, root, bytes);
        }
        catch (Exception e) when (e is JsonException or FormatException)
        {
            throw new IOException($"cannot use '{path}': {e.Message}", e);
        }
    }
}

/// <summary>A read <c>mcs.json</c>: where it is, its parsed top level, and its bytes (<see cref="McsDefinitionsFile.Read"/>).</summary>
internal sealed record McsDefinitions(string Path, JsonObject Root, byte[] Bytes);
