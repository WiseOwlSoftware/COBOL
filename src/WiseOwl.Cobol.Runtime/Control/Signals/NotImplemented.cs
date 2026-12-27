// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control.Signals;

/// <summary>
/// The emit-side helpers the generated C# calls for an unsupported construct. <see cref="Run"/> is used in
/// statement position (a <c>void</c> call, no unreachable-code warning); <see cref="Value{T}"/> is used in
/// expression position (it returns a value by signature but always throws), so an unsupported
/// operand can sit anywhere a value is required and still fail loud at run time.
/// </summary>
[GeneratedCodeCallable]
public static class NotImplemented
{
    /// <summary>Throw for an unsupported construct reached in statement position.</summary>
    /// <param name="feature">The name of the construct, for the message.</param>
    [GeneratedCodeCallable]
    public static void Run(string feature) => throw new NotImplementedCobolFeatureException(feature);

    /// <summary>Throw for an unsupported construct reached in expression position (typed for the call site).</summary>
    /// <param name="feature">The name of the construct, for the message.</param>
    [GeneratedCodeCallable]
    public static T Value<T>(string feature) => throw new NotImplementedCobolFeatureException(feature);
}
