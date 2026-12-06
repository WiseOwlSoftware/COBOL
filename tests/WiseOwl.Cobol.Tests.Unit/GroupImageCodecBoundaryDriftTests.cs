// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE GROUP IMAGE CODEC IS THREE JOBS IN THREE TYPES (kb/Work PB2337; docs/rearchitecture/DESIGN-architecture-review.md
/// §8.3, census R0-0042).
/// <para>The extract split one 1,400-line type into the run-time image a record struct carries (<c>GroupImageCodec</c>:
/// <c>AsImage</c>/<c>FromImage</c>, the variable-length group's current image, carrier and record layout), the
/// compile-time INITIAL image a byte-addressed area starts at (<c>ImageInitializer</c>), and the USAGE BIT faces
/// (<c>BitImageCodec</c>). What keeps the seams true, without a list of member names that a rename would outlive:</para>
/// <list type="bullet">
/// <item>the run-time codec reads no VALUE clause: it declares no member, and takes no constructor parameter, of the
/// seed's types (<see cref="ValueInitializer"/>, <see cref="SeedRecipe"/>, <see cref="Subscripts"/>), so a second
/// seeder cannot grow back inside it;</item>
/// <item>the initializer emits no member of the record struct: no method of it takes a <see cref="CodeWriter"/>;</item>
/// <item>the bit codec holds no state, and the stored implicit bit filler (<see cref="BitFiller"/>, kb/Work PB3564) is
/// read and written by it alone among the three, so the two faces and the run packing cannot each place it.</item>
/// </list>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class GroupImageCodecBoundaryDriftTests
{
    private const BindingFlags Everything =
        BindingFlags.Instance | BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    /// <summary>True when <paramref name="t"/> is, or is built from (a type argument or an element), <paramref name="target"/>.</summary>
    private static bool Mentions(Type t, Type target) =>
        t == target
        || (t.HasElementType && Mentions(t.GetElementType()!, target))
        || (t.IsGenericType && t.GetGenericArguments().Any(a => Mentions(a, target)));

    /// <summary>Every type a declared member of <paramref name="owner"/> names: field and property types, method and
    /// constructor parameters and returns, and the same for its nested types (the record structs it declares).</summary>
    private static IEnumerable<(string Member, Type Type)> DeclaredTypes(Type owner)
    {
        foreach (var member in owner.GetMembers(Everything))
        {
            var types = member switch
            {
                FieldInfo f => [f.FieldType],
                PropertyInfo p => [p.PropertyType],
                MethodInfo m => m.GetParameters().Select(x => x.ParameterType).Append(m.ReturnType).ToArray(),
                ConstructorInfo c => c.GetParameters().Select(x => x.ParameterType).ToArray(),
                _ => Array.Empty<Type>(),
            };
            foreach (var t in types) yield return ($"{owner.Name}.{member.Name}", t);
        }
        foreach (var nested in owner.GetNestedTypes(Everything))
            foreach (var d in DeclaredTypes(nested)) yield return d;
    }

    private static List<string> Offenders(Type owner, params Type[] forbidden) =>
        DeclaredTypes(owner)
            .SelectMany(d => forbidden.Where(f => Mentions(d.Type, f)).Select(f => $"{d.Member} mentions {f.Name}"))
            .Distinct().ToList();

    [Fact]
    public void TheRunTimeCodec_ReadsNoValueClause()
    {
        Assert.True(DeclaredTypes(typeof(GroupImageCodec)).Count() >= 20,
            "the scan found almost nothing on GroupImageCodec — the reflection no longer reaches its members");
        var offenders = Offenders(typeof(GroupImageCodec), typeof(ValueInitializer), typeof(SeedRecipe), typeof(Subscripts));
        Assert.True(offenders.Count == 0,
            "GroupImageCodec names a type of the compile-time seed — the INITIAL image is ImageInitializer's, and the "
            + "run-time codec composes only what a record struct holds now:\n  " + string.Join("\n  ", offenders));
    }

    [Fact]
    public void TheInitializer_EmitsNoMember()
    {
        var offenders = Offenders(typeof(ImageInitializer), typeof(CSharpRecorder));
        Assert.True(offenders.Count == 0,
            "ImageInitializer takes a CSharpRecorder — it composes initial-value EXPRESSIONS; the members a record struct "
            + "carries are emitted by GroupImageCodec and BitImageCodec:\n  " + string.Join("\n  ", offenders));
    }

    [Fact]
    public void TheBitCodec_IsStatelessAndAloneOwnsTheStoredBitFiller()
    {
        Assert.True(typeof(BitImageCodec) is { IsAbstract: true, IsSealed: true },
            "BitImageCodec is no longer a static class — its faces are functions of the description alone");
        Assert.Contains(DeclaredTypes(typeof(BitImageCodec)), d => Mentions(d.Type, typeof(BitFiller)));
        var offenders = Offenders(typeof(GroupImageCodec), typeof(BitFiller))
            .Concat(Offenders(typeof(ImageInitializer), typeof(BitFiller))).ToList();
        Assert.True(offenders.Count == 0,
            "a stored bit filler is handled outside BitImageCodec — the faces and the run packing read and write it "
            + "there alone (kb/Work PB3564):\n  " + string.Join("\n  ", offenders));
    }

    /// <summary>⛔ THE PHYSICAL LAYOUT IS THE DECLARATION'S ALONE (kb/Work PB6279). It used to carry each field's initializer
    /// text, so it held set-once <c>null!</c> back-edges to the VALUE and image initializers that walk it (a four-type cycle
    /// any construction outside one order turned into a NullReferenceException) and keyed its memo on every context an
    /// initializer varies with (kb/Work PB1134). It names no initializer now, and the VALUE recipe names neither the slicer nor
    /// the field initializer above it, so every dependency is a constructor parameter.</summary>
    [Fact]
    public void TheLayout_NamesNoInitializer_AndTheRecipeHasNoBackEdge()
    {
        Assert.True(DeclaredTypes(typeof(PhysicalModel)).Count() >= 10,
            "the scan found almost nothing on PhysicalModel — the reflection no longer reaches its members");
        var offenders = Offenders(typeof(PhysicalModel),
                typeof(ValueInitializer), typeof(ImageInitializer), typeof(FieldInitializer), typeof(GroupValueSlicer), typeof(SeedRecipe))
            .Concat(Offenders(typeof(ValueInitializer), typeof(GroupValueSlicer), typeof(FieldInitializer), typeof(PhysicalModel)))
            .ToList();
        Assert.True(offenders.Count == 0,
            "the declaration-only layout or the VALUE recipe names a type above it — a field's initializer is "
            + "FieldInitializer's, asked where the field is written (kb/Work PB6279):\n  " + string.Join("\n  ", offenders));
    }

    /// <summary>⛔ AN AREA'S INITIAL STORAGE IS COMPOSED IN ONE PLACE (kb/Work PB6262): the Tier-B backing's declaration, its
    /// static reset and its method-local declaration, an ADDRESS-OF cell's declaration, per-activation re-seed and static
    /// re-seed, a formal's fresh area and an EXTERNAL record's seed each wrote <c>StrStore(ImageInitOf(…), width)</c> (and a
    /// cell its dynamic-length half) for itself, so agreement between the first activation and the state after a CANCEL
    /// (§2023:14.6.2.3.2) was a coincidence of today's arguments. Every one asks <see cref="ImageInitializer.AreaImage"/> /
    /// <see cref="ImageInitializer.NewCell"/> / <see cref="ImageInitializer.ReseedCell"/>; no other compiler file asks
    /// <c>ImageInitOf</c> or wraps a composed image in a <c>StorageCell</c> by hand.</summary>
    [Fact]
    [Trait("Sweep", "tree")]
    public void AnAreasInitialStorage_IsComposedByTheOneComposer()
    {
        var offenders = new List<string>();
        foreach (string file in Directory.EnumerateFiles(TestRepo.Src("WiseOwl.Cobol.Backend.CSharp"), "*.cs", SearchOption.AllDirectories))
        {
            if (Path.GetFileName(file) is "ImageInitializer.cs") continue;
            int n = 0;
            foreach (string line in File.ReadLines(file))
            {
                n++;
                string code = line.TrimStart();
                if (code.StartsWith("//", StringComparison.Ordinal)) continue;
                if (code.Contains("ImageInitOf(", StringComparison.Ordinal)
                    || code.Contains("new StorageCell {{ Ref = {", StringComparison.Ordinal))
                    offenders.Add($"{Path.GetFileName(file)}:{n}: {code}");
            }
        }
        Assert.True(offenders.Count == 0,
            "an area's initial storage is composed outside ImageInitializer.AreaImage / NewCell / ReseedCell — the declaration, "
            + "the per-activation re-seed and __ResetStatics must start from one composition (kb/Work PB6262):\n  "
            + string.Join("\n  ", offenders));
    }
}
