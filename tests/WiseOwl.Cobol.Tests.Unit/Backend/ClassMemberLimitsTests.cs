// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Emit;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>A class of the generated program with more members than the .NET runtime loads (kb/Work PB8470; <see cref="ClassMemberLimits"/>): every back end refuses the program with COBOL9741, and
/// writes no assembly. The programs are small and the limits smaller, since one past the runtime's own limits takes minutes to compile; the runtime's own numbers are asked of the runtime.</summary>
public sealed class ClassMemberLimitsTests
{
    /// <summary>An outermost program with 80 numeric items of level 77 (80 instance fields, and a static field for the description of each), a contained program with 60 references to a function (two
    /// methods for each), and the function.</summary>
    private static string Source()
    {
        string items = string.Concat(Enumerable.Range(1, 80).Select(i => $"77 N{i} PIC 9(4).\n"));
        string references = string.Concat(Enumerable.Repeat("MOVE FTWO(1) TO C.\n", 60));
        return "IDENTIFICATION DIVISION.\nFUNCTION-ID. FTWO.\nDATA DIVISION.\nLINKAGE SECTION.\n01 P PIC 9.\n01 R PIC 9.\nPROCEDURE DIVISION USING P RETURNING R.\nMOVE P TO R.\nGOBACK.\nEND FUNCTION FTWO.\n"
            + "IDENTIFICATION DIVISION.\nPROGRAM-ID. OUTERP.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\nFUNCTION FTWO.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n" + items
            + "PROCEDURE DIVISION.\nCALL \"INNERP\".\nSTOP RUN.\n"
            + "IDENTIFICATION DIVISION.\nPROGRAM-ID. InnerP.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 C PIC 9.\nPROCEDURE DIVISION.\n" + references + "GOBACK.\nEND PROGRAM InnerP.\nEND PROGRAM OUTERP.\n";
    }

    private static CodeGenBackend BackEnd(string name, ClassMemberLimits limits) => name switch
    {
        "srm" => new SrmBackend { MemberLimits = limits },
        "cecil" => new CecilBackend { MemberLimits = limits },
        _ => new RoslynBackend { MemberLimits = limits },
    };

    private static CompilerDriver.Result Compile(string directory, string backEnd, int edition, ClassMemberLimits limits)
    {
        string path = Path.Combine(directory, "members.cob");
        File.WriteAllText(path, Source());
        return CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), Path.Combine(directory, "members.dll"), SourceFormat: InitialReferenceFormat.Free), BackEnd(backEnd, limits));
    }

    public static TheoryData<string, int, string, string, string> Refusals()
    {
        var data = new TheoryData<string, int, string, string, string>();
        foreach (var (backEnd, edition, rule) in new[] { ("csharp", 2023, "\u00a72023:4.5"), ("srm", 2014, "\u00a72014:3.5"), ("cecil", 2002, "\u00a72002:3.4") })
        {
            data.Add(backEnd, edition, rule, "methods", "the program InnerP needs ");
            data.Add(backEnd, edition, rule, "instance", "the program OUTERP needs ");
            data.Add(backEnd, edition, rule, "static", "the program OUTERP needs ");
        }
        return data;
    }

    [Theory]
    [MemberData(nameof(Refusals))]
    public void AClassPastALimit_IsRefusedWithTheCompilersOwnDiagnostic(string backEnd, int edition, string rule, string kind, string names)
    {
        var limits = kind switch
        {
            "methods" => ClassMemberLimits.Runtime with { Methods = 100 },
            "instance" => ClassMemberLimits.Runtime with { InstanceFields = 79 },
            _ => ClassMemberLimits.Runtime with { StaticFields = 79 },
        };
        string directory = ScratchDirectory.Create("members-");
        try
        {
            var result = Compile(directory, backEnd, edition, limits);
            Assert.Equal(CompilerDriver.Outcome.BindError, result.Status);
            string error = Assert.Single(result.Errors);
            Assert.Contains("COBOL9741", error, StringComparison.Ordinal);
            Assert.Contains(names, error, StringComparison.Ordinal);
            Assert.Contains(kind == "methods" ? " methods in one generated .NET class, and the .NET runtime loads a class of at most 100 "
                : " data fields in one generated .NET class, and the .NET runtime loads a class of at most 79 ", error, StringComparison.Ordinal);
            Assert.Contains(rule, error, StringComparison.Ordinal);
            Assert.Empty(Directory.EnumerateFiles(directory, "*.dll"));
            Assert.Empty(Directory.EnumerateFiles(directory, "*.pdb"));
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    [Theory]
    [InlineData("csharp")]
    [InlineData("srm")]
    [InlineData("cecil")]
    public void AClassAtALimit_IsWritten_AndOneMemberMoreIsNot(string backEnd)
    {
        string directory = ScratchDirectory.Create("members-");
        try
        {
            Assert.Empty(Compile(directory, backEnd, 2023, ClassMemberLimits.Runtime).Errors);
            using var image = File.OpenRead(Path.Combine(directory, "members.dll"));
            Assert.Null(ClassMemberLimits.Runtime.FirstExcess(image));
            foreach (var kind in Enum.GetValues<ClassMemberKind>())
            {
                // the count of the class with the most members of the kind: raise the limit to each class found until none is
                int most = 0;
                while (With(kind, most).FirstExcess(image) is { } more)
                {
                    Assert.Equal((kind, most), (more.Kind, more.Limit));
                    Assert.True(more.Count > most);
                    most = more.Count;
                }
                Assert.True(most >= (kind == ClassMemberKind.Method ? 120 : 80), $"{kind}: {most}");
                Assert.Equal(most, With(kind, most - 1).FirstExcess(image)!.Count);
            }
        }
        finally { ScratchDirectory.Remove(directory); }

        static ClassMemberLimits With(ClassMemberKind kind, int limit) => kind switch
        {
            ClassMemberKind.Method => ClassMemberLimits.Runtime with { Methods = limit },
            ClassMemberKind.InstanceField => ClassMemberLimits.Runtime with { InstanceFields = limit },
            _ => ClassMemberLimits.Runtime with { StaticFields = limit },
        };
    }

    /// <summary>The numbers are the runtime's: it loads a class of exactly so many members, and none of one more.</summary>
    [Fact]
    public void TheRuntime_LoadsAClassAtEachLimit_AndNotOnePastIt()
    {
        var limits = ClassMemberLimits.Runtime;
        Assert.True(Loads(limits.Methods, 0, 0));
        Assert.False(Loads(limits.Methods + 1, 0, 0));
        Assert.True(Loads(0, limits.InstanceFields, limits.StaticFields));
        Assert.False(Loads(0, limits.InstanceFields + 1, 0));
        Assert.False(Loads(0, 0, limits.StaticFields + 1));
    }

    private static bool Loads(int methods, int instanceFields, int staticFields)
    {
        var type = AssemblyBuilder.DefineDynamicAssembly(new AssemblyName("members"), AssemblyBuilderAccess.RunAndCollect).DefineDynamicModule("members").DefineType("Members", TypeAttributes.Public);
        if (methods > 0) type.DefineDefaultConstructor(MethodAttributes.Public);   // one of the methods, which the builder would add
        for (int i = 1; i < methods; i++) type.DefineMethod("m", MethodAttributes.Public | MethodAttributes.Static, typeof(void), null).GetILGenerator().Emit(OpCodes.Ret);
        for (int i = 0; i < instanceFields; i++) type.DefineField("f", typeof(int), FieldAttributes.Public);
        for (int i = 0; i < staticFields; i++) type.DefineField("s", typeof(int), FieldAttributes.Public | FieldAttributes.Static);
        try
        {
            RuntimeHelpers.GetUninitializedObject(type.CreateType());
            return true;
        }
        catch (TypeLoadException) { return false; }
    }
}
