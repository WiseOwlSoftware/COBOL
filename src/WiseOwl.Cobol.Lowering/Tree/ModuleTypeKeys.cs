// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE ONE KEY A DECLARED TYPE IS NAMED BY (kb/Work PB7251; DESIGN-emit-tree.md section 6): a <see cref="ModuleType"/> names a type by its qualified name (<c>Outer.Inner</c>), except a
/// PRIVATE RECORD STRUCT nested in another type, the record struct a data description declares for a group (<c>_T_&lt;uid&gt;</c>, <c>RecordStructEmitter</c>), which is named by its
/// simple name module-wide. C# names such a type by its simple name from every scope that sees it (a contained program's class is nested in its container's, so it reads the
/// container's structs bare), the generated names are unique to a data description, and every producer of a group's type
/// (<c>StorageTypes</c>, <c>PlaceTree</c>, the seeds) names it by that name without knowing the class that declares it. A second private record struct of one simple name is refused by D1.
/// The checker (<c>EmitTreeChecker.Declare</c>) and the IL printer (<c>IlPrinter.DefineType</c>) read the key from here.
/// </summary>
public static class ModuleTypeKeys
{
    /// <summary>The key of <paramref name="type"/> declared inside the type whose key is <paramref name="outerKey"/> (null at the module's top level).</summary>
    public static string Of(TypeDecl type, string? outerKey) =>
        outerKey is null || type is { Kind: TypeDeclKind.RecordStruct, Visibility: Visibility.Private } ? type.Name : outerKey + "." + type.Name;
}
