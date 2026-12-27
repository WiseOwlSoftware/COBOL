// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Runtime.Control;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Every fault of the sibling-module probe's load-and-register step is the CALL's
/// "not located" condition (ISO/IEC 1989:2023 §2023:14.9.4.4 GR3b), cite.py OK: "If the program cannot be located ... the
/// EC-PROGRAM-NOT-FOUND exception condition is set to exist"), including the <see cref="PlatformNotSupportedException"/> a
/// native-AOT application's <c>AssemblyLoadContext.LoadFromAssemblyPath</c> throws when it left the
/// <c>WiseOwl.Cobol.Runtime.DynamicProbe</c> switch on (DESIGN-external-repository §15.5). A native-AOT host cannot be run
/// here, so the classification the probe's catch applies is exercised directly.</summary>
public sealed class ProbeFaultClassificationTests
{
    [Fact]
    public void ANativeAotLoadRefusal_IsClassified_WithTheReasonToSetTheSwitch()
    {
        string? why = SiblingModuleProbe.ProbeFaultReason("/app/X.dll", new PlatformNotSupportedException("no loader"));
        Assert.NotNull(why);
        Assert.Contains("/app/X.dll", why, StringComparison.Ordinal);
        Assert.Contains("WiseOwl.Cobol.Runtime.DynamicProbe", why, StringComparison.Ordinal);
        Assert.Contains("native-AOT", why, StringComparison.Ordinal);
    }

    [Fact]
    public void ARegistrarFaultThatArrivesWrapped_IsClassified_WithTheRegistrarsOwnMessage()
    {
        var wrapped = new TargetInvocationException(new InvalidOperationException("registrar broke"));
        Assert.Equal("'/app/X.dll': registrar broke", SiblingModuleProbe.ProbeFaultReason("/app/X.dll", wrapped));
        Assert.NotNull(SiblingModuleProbe.ProbeFaultReason("/app/X.dll", new FileNotFoundException("gone")));
        Assert.NotNull(SiblingModuleProbe.ProbeFaultReason("/app/X.dll", new BadImageFormatException("not an assembly")));
    }

    /// <summary>What a trimmed application meets that did not root the assemblies of the .NET library a compiled program names (DESIGN-external-repository §15.5): the reason lists them.</summary>
    [Fact]
    public void APartOfTheNetLibraryThatWasTrimmed_IsToldWithTheAssembliesToRoot()
    {
        Exception[] absent = [Assert.Throws<TypeLoadException>(() => typeof(object).Assembly.GetType("System.NoSuchType", throwOnError: true)),
            Assert.Throws<FileNotFoundException>(() => System.Reflection.Assembly.Load("System.NoSuchLibrary, Version=1.0.0.0"))];
        Assert.All(absent, e =>
        {
            string? why = SiblingModuleProbe.ProbeFaultReason("/app/X.dll", e);
            Assert.NotNull(why);
            Assert.Contains("TrimmerRootAssembly", why, StringComparison.Ordinal);
            Assert.All(RuntimeFeatures.TrimmerRoots, root => Assert.Contains(root, why, StringComparison.Ordinal));
        });
    }

    [Fact]
    public void AFaultTheProbeDoesNotClassify_IsNotSwallowed()
    {
        Assert.Null(SiblingModuleProbe.ProbeFaultReason("/app/X.dll", new InvalidOperationException("a bug")));
        Assert.Null(SiblingModuleProbe.ProbeFaultReason("/app/X.dll", new OutOfMemoryException()));
    }
}
