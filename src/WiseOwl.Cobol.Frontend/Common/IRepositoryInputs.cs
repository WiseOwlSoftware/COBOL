// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Common;

/// <summary>
/// The part of a compilation's ambient-input record (<see cref="CompilationInputs"/>, the one gateway) that
/// the external repository's reader uses (ISO §2023:8.13): the existence probes of the
/// places named on the command line, each recorded with its answer, and the mark that the compilation consulted the
/// repository. The binder sees the record through this interface because it sits below the front end's pipeline
/// (the binder may read the front end's common layer, never its pipeline).
/// </summary>
public interface IRepositoryInputs
{
    /// <summary>Probe whether a file exists, recording the answer (<see cref="CompilationInputs.FileExists"/>).</summary>
    bool FileExists(string path);

    /// <summary>Probe whether a directory exists, recording the answer (<see cref="CompilationInputs.DirectoryExists"/>).</summary>
    bool DirectoryExists(string path);

    /// <summary>Record that the compilation consulted the external repository
    /// (<see cref="CompilationInputs.ReadsRepository"/>).</summary>
    void RecordRepositoryRead();

    /// <summary>Record that a place of the repository was looked in: a directory, whose every assembly was a candidate, or one assembly.</summary>
    void RecordRepositoryPlace(string path, bool isDirectory);
}
