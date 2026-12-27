// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The record of a function-pointer formal, filled at the activation boundary by the SET of §2023:14.2.3 GR9 and GR10 when
/// the argument is <c>ADDRESS OF FUNCTION identifier-1</c>. The function is located when the argument is evaluated, so its
/// signature is first compared as the conformance of the argument (§2023:14.9.4.4 GR3d; a function's, §2023:8.4.3.2.3 SR13),
/// when both elements check that, and the SET follows, under §2023:14.9.39.4 GR14
/// (<see cref="ProgramAddresses.SentFunctionPointer"/>). Every other address is screened where the activating element
/// evaluates it, and crosses unchanged.
/// </summary>
/// <param name="Signature">The identity of the signature of the formal's prototype.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class FunctionLanding(string Signature) : CarrierLanding
{
    /// <inheritdoc/>
    public override CobolArg Land(in CobolArg arg, NumProfile? formal, bool checking) =>
        arg.LocatedFunctionChecking is { } check && arg.Carrier is ManagedPointer<FunctionPointer> { Value: var address }
            ? arg with { Carrier = ManagedPointer<FunctionPointer>.Cell(RunUnit.Current.Programs.Addresses.SentFunctionPointer(address, Signature, check)), LocatedFunctionChecking = null }
            : arg;
}
