// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.ExceptionServices;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ A PASS OVER THE FINISHED MODULE HAS A STACK OF ITS OWN. A pass goes as deep as the statements nest, an EVALUATE of 1,500 WHEN phrases as deep as so many ELSE IFs, so on the caller's stack it
/// would lose a program the back end compiles (<see cref="Closures.Convert(EmitModule)"/>, <see cref="BodyDivision.Divide"/>).
/// </summary>
internal static class DeepStack
{
    /// <summary>The stack of a pass, reserved and committed as it is used.</summary>
    private const int StackBytes = 256 * 1024 * 1024;

    /// <summary>What <paramref name="pass"/> returns, run on a deep stack; an exception of it is thrown to the caller.</summary>
    public static EmitModule Run(Func<EmitModule> pass)
    {
        EmitModule? result = null;
        ExceptionDispatchInfo? thrown = null;
        var thread = new Thread(() =>
        {
            try { result = pass(); }
            catch (Exception exception) { thrown = ExceptionDispatchInfo.Capture(exception); }
        }, StackBytes);
        thread.Start();
        thread.Join();
        thrown?.Throw();
        return result!;
    }
}
