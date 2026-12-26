// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The naming of the group's file connectors and communication descriptions in the run unit, once name resolution is done
/// (<see cref="FileConnectorKey"/>, the one rule every owner's files are keyed by).</summary>
internal static class FileConnectorKeys
{
    /// <summary>State the run-unit keys of each program's file connectors and communication descriptions, under its registry key (<see cref="FileConnectorKey"/>:
    /// a program's file is internal to it, §2023:8.6.3; an EXTERNAL file is one connector per run unit, §2023:13.18.22.4 GR4a). Each
    /// <see cref="FileModel"/> lives in exactly one unit's Files list (a container's GLOBAL file is reached through the contained unit's
    /// VisibleFiles only), so no model is keyed twice.</summary>
    internal static void QualifyPrograms(IReadOnlyList<BoundUnit> units)
    {
        foreach (var unit in units)
            foreach (var file in unit.Data.Files.Declared)
                file.ConnectorKey = FileConnectorKey.Of(file, unit.RegistryKey, FileKeyOwner.Program);
        foreach (var unit in units)
            foreach (var cd in unit.Data.Communication.Declared)
                cd.Key = unit.RegistryKey + "::" + cd.Name;
    }

    /// <summary>State the run-unit keys of a class's OBJECT and FACTORY file connectors, each half under its own
    /// band (<see cref="FileConnectorKey"/>, the one rule every owner's files are keyed by).</summary>
    internal static void QualifyClass(OoClassUnit cls)
    {
        foreach (var f in cls.Data.Files.Declared) f.ConnectorKey = FileConnectorKey.Of(f, cls.Symbol.RunUnitKey, FileKeyOwner.ObjectHalf);
        foreach (var f in cls.FactoryData.Files.Declared) f.ConnectorKey = FileConnectorKey.Of(f, cls.Symbol.RunUnitKey, FileKeyOwner.FactoryHalf);
    }
}
