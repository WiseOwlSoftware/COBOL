// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The predefined NULL written as an argument: the carrier of <c>USING [BY CONTENT | BY VALUE]
/// NULL</c> on a CALL or a user-defined function activation. NULL is an identifier, not a literal (§2023:8.4.3.1.2
/// Format 8, predefined-address; Format 6's NULL object reference), and §2023:8.4.3.10.3 SR1a admits it "as an argument
/// in a program-prototype format CALL statement, a function-prototype format function activation, or a method
/// invocation". Its category is decided by "the associated data item's class" (the formal's) which the activating
/// element does not know when §2023:12.3.8.4 GR10c takes the details from an external repository. So the carrier holds
/// no storage of any type: the formal's slot adapter (<see cref="CobolArgAdapt.Slot{T}"/> /
/// <see cref="CobolArgAdapt.SlotValue{T}"/>) supplies a fresh cell holding the null of its own carrier, and every
/// other adapter's type switch refuses it as EC-PROGRAM-ARG-MISMATCH (§2023:14.8.2.3.3: only a formal of class pointer or
/// object reference takes its argument by a SET, and §2023:14.9.25.3 SR1 bars class pointer and object from a MOVE).
/// <para>It is a present argument (<see cref="ManagedPointer.IsNull"/> false): <see cref="ManagedPointer.Null"/> as a
/// carrier is the omitted argument (§2023:14.9.4.4 GR11), which is a different fact, a NULL argument makes the
/// omitted-argument condition false and the formal's value the null address.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class PredefinedNullArgument : ManagedPointer
{
    /// <summary>The one instance; the carrier is stateless and never written through.</summary>
    [GeneratedCodeCallable]
    public static readonly PredefinedNullArgument Instance = new();

    private PredefinedNullArgument() { }
}
