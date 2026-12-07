// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>Marks a public runtime member (or type) that a compiled COBOL program may call or name (kb/Work PB6850, plan W1-9).
/// <c>WiseOwl.Cobol.Backend.Cil.SourceGen</c> (its <c>RuntimeMembersGenerator</c>) reads the mark from the runtime's compiled symbols and emits the member's entry in
/// <c>WiseOwl.Cobol.Backend.Cil.Catalog.RuntimeMembers</c>, the one catalogue both CIL writers import references from, so a
/// runtime member is named by a canonical signature and never by a reflection object. On a type the mark makes the TYPE
/// referenceable (its members are marked one by one); on a property it covers both accessors. It carries no behavior and
/// nothing reads it at run time. The drift test <c>RuntimeMemberCatalogueDriftTests</c> (D3) requires every runtime member a
/// generated assembly references to be so marked.</summary>
[AttributeUsage(AttributeTargets.Method | AttributeTargets.Constructor | AttributeTargets.Property | AttributeTargets.Field
    | AttributeTargets.Class | AttributeTargets.Struct | AttributeTargets.Interface | AttributeTargets.Enum | AttributeTargets.Delegate,
    Inherited = false)]
public sealed class GeneratedCodeCallableAttribute : Attribute;
