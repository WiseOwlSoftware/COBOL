// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using System.Runtime.CompilerServices;
using System.Runtime.Loader;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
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
            var error = Assert.Single(result.Diagnostics.Errors());
            Assert.Equal("COBOL9741", error.Code);
            Assert.Contains(names, error.ToString(), StringComparison.Ordinal);
            Assert.Contains(kind == "methods" ? " methods in one generated .NET class, and the .NET runtime loads a class of at most 100 "
                : " data fields in one generated .NET class, and the .NET runtime loads a class of at most 79 ", error.ToString(), StringComparison.Ordinal);
            Assert.Contains(rule, error.ToString(), StringComparison.Ordinal);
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
            Assert.Empty(Compile(directory, backEnd, 2023, ClassMemberLimits.Runtime).Diagnostics.Errors());
            using var image = File.OpenRead(Path.Combine(directory, "members.dll"));
            Assert.Null(ClassMemberLimits.Runtime.FirstExcess(image, []));
            foreach (var kind in Enum.GetValues<ClassMemberKind>())
            {
                // the count of the class with the most members of the kind: raise the limit to each class found until none is
                int most = 0;
                while (With(kind, most).FirstExcess(image, []) is { } more)
                {
                    Assert.Equal((kind, most), (more.Kind, more.Limit));
                    Assert.True(more.Count > most);
                    most = more.Count;
                }
                Assert.True(most >= (kind == ClassMemberKind.Method ? 120 : 80), $"{kind}: {most}");
                Assert.Equal(most, With(kind, most - 1).FirstExcess(image, [])!.Count);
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

    /// <summary>Three classes, each the superclass of the next: ACLS and BCLS with 50 object items that have the PROPERTY clause (an instance field, two virtual methods and two that are not virtual each) and 50 factory items,
    /// CCLS with none. A numeric item also has a static field.</summary>
    private static string[] Lineage()
    {
        static string Class(string name, string superclass, int items)
        {
            string Data(string prefix, string clause) => items == 0 ? "" : "DATA DIVISION.\nWORKING-STORAGE SECTION.\n"
                + string.Concat(Enumerable.Range(1, items).Select(i => $"77 {name}{prefix}{i} PIC 9(4){clause}.\n"));
            return $"IDENTIFICATION DIVISION.\nCLASS-ID. {name} INHERITS FROM {superclass}.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\nCLASS {superclass}.\n"
                + $"IDENTIFICATION DIVISION.\nFACTORY.\n{Data("F", "")}END FACTORY.\nIDENTIFICATION DIVISION.\nOBJECT.\n{Data("O", " PROPERTY")}END OBJECT.\nEND CLASS {name}.\n";
        }
        return [Class("ACLS", "BASE", 50), Class("BCLS", "ACLS", 50), Class("CCLS", "BCLS", 0)];
    }

    /// <summary>The runtime counts a class's inherited instance fields and virtual methods with its own, in whichever module the superclass is, and no inherited static field.</summary>
    [Theory]
    [InlineData("csharp", false)]
    [InlineData("srm", false)]
    [InlineData("cecil", false)]
    [InlineData("csharp", true)]
    [InlineData("srm", true)]
    [InlineData("cecil", true)]
    public void AClassWhoseInheritedMembersPassALimit_IsRefused(string backEnd, bool modules)
    {
        string directory = ScratchDirectory.Create("members-");
        try
        {
            string[] classes = Lineage();
            // each superclass in a module of the external repository, which is the output directory, or the three in one group
            if (modules)
            {
                Assert.Empty(CompileText("acls", classes[0], ClassMemberLimits.Runtime).Diagnostics.Errors());
                Assert.Empty(CompileText("bcls", classes[1], ClassMemberLimits.Runtime).Diagnostics.Errors());
            }
            // CCLS alone declares next to nothing and inherits 100 fields and 200 virtual methods; BCLS declares 50 fields and 200 methods, as ACLS does, and inherits 50 fields and 100 virtual methods; each has 150 static fields
            (string name, string text, string refused, int methods) = modules ? ("ccls", classes[2], "CCLS", 199) : ("group", string.Concat(classes), "BCLS", 299);

            Refused(ClassMemberLimits.Runtime with { InstanceFields = 99 }, " data fields in one generated .NET class (");
            Refused(ClassMemberLimits.Runtime with { Methods = methods }, " methods in one generated .NET class (");
            Assert.Empty(CompileText(name, text, ClassMemberLimits.Runtime with { StaticFields = 199 }).Diagnostics.Errors());

            void Refused(ClassMemberLimits limits, string members)
            {
                var result = CompileText(name, text, limits);
                var error = Assert.Single(result.Diagnostics.Errors());
                Assert.Equal("COBOL9741", error.Code);
                Assert.Contains($"the class {refused} needs ", error.Message, StringComparison.Ordinal);
                Assert.Contains(members, error.ToString(), StringComparison.Ordinal);
                Assert.Contains(" of them inherited), ", error.Message, StringComparison.Ordinal);
                Assert.False(File.Exists(Path.Combine(directory, name + ".dll")));
            }
        }
        finally { ScratchDirectory.Remove(directory); }

        CompilerDriver.Result CompileText(string name, string text, ClassMemberLimits limits)
        {
            string path = Path.Combine(directory, name + ".cob");
            File.WriteAllText(path, text);
            return CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023), Path.Combine(directory, name + ".dll"), SourceFormat: InitialReferenceFormat.Free), BackEnd(backEnd, limits));
        }
    }

    /// <summary>What one class of <see cref="Image"/> declares.</summary>
    private readonly record struct Shape(int StaticMethods = 0, int NewVirtuals = 0, int Overrides = 0, int InstanceFields = 0, int StaticFields = 0, int Constants = 0);

    public static TheoryData<string> Shapes() => ["methods", "instance fields", "static fields", "constants", "inherited instance fields", "inherited static fields", "inherited methods",
        "inherited virtual methods", "overrides", "virtual methods of a value type"];

    /// <summary>The numbers and the rule of what counts are the runtime's: it loads the derived class of an image exactly when no excess is found in it, at a limit and one past it.</summary>
    [Theory]
    [MemberData(nameof(Shapes))]
    public void TheRuntime_LoadsAClassAtALimit_AndNotOnePastIt(string shape)
    {
        var (methods, instance, statics) = ClassMemberLimits.Runtime;
        (Shape Superclass, Func<int, Shape> Derived, int Most, bool IsLimit) tried = shape switch
        {
            "methods" => (default, n => new Shape(StaticMethods: n), methods, true),
            "instance fields" => (default, n => new Shape(InstanceFields: n, StaticFields: statics), instance, true),
            "static fields" => (default, n => new Shape(StaticFields: n, InstanceFields: instance), statics, true),
            "constants" => (default, n => new Shape(Constants: n), statics, false),
            "inherited instance fields" => (new Shape(InstanceFields: 40_000), n => new Shape(InstanceFields: n), instance - 40_000, true),
            "inherited static fields" => (new Shape(StaticFields: 40_000), n => new Shape(StaticFields: n), statics - 40_000, false),
            "inherited methods" => (new Shape(StaticMethods: 40_000), n => new Shape(StaticMethods: n), methods - 40_000, false),
            "inherited virtual methods" => (new Shape(NewVirtuals: 40_000), n => new Shape(StaticMethods: n), methods - 40_000, true),
            "overrides" => (new Shape(NewVirtuals: 20_000), n => new Shape(StaticMethods: n, Overrides: 20_000), methods - 20_000, true),
            _ => (default, n => new Shape(StaticMethods: n, NewVirtuals: 10), methods - 20, true),
        };
        bool isValueType = shape == "virtual methods of a value type";
        Check(tried.Most, loads: true);
        Check(tried.Most + 1, loads: !tried.IsLimit);

        void Check(int count, bool loads)
        {
            byte[] image = Image(tried.Superclass, tried.Derived(count), isValueType);
            Assert.Equal(loads, Loads(image));
            using var stream = new MemoryStream(image);
            Assert.Equal(loads, ClassMemberLimits.Runtime.FirstExcess(stream, []) is null);
        }
    }

    private static bool Loads(byte[] image)
    {
        var context = new AssemblyLoadContext("members", isCollectible: true);
        try
        {
            using var stream = new MemoryStream(image);
            RuntimeHelpers.GetUninitializedObject(context.LoadFromStream(stream).GetType("Derived", throwOnError: true)!);
            return true;
        }
        catch (TypeLoadException) { return false; }
        finally { context.Unload(); }
    }

    /// <summary>An assembly of the class Superclass and the class Derived, whose superclass it is; or of a Derived that is a value type.</summary>
    private static byte[] Image(Shape superclass, Shape derived, bool isValueType)
    {
        var metadata = new MetadataBuilder();
        metadata.AddModule(0, metadata.GetOrAddString("members.dll"), metadata.GetOrAddGuid(Guid.NewGuid()), default, default);
        metadata.AddAssembly(metadata.GetOrAddString("members"), new Version(1, 0, 0, 0), default, default, default, AssemblyHashAlgorithm.None);
        AssemblyName core = AssemblyName.GetAssemblyName(AssemblyPackager.ReferenceAssemblyPaths.Single(p => Path.GetFileNameWithoutExtension(p) == "System.Runtime"));
        var runtime = metadata.AddAssemblyReference(metadata.GetOrAddString(core.Name!), core.Version!, default, metadata.GetOrAddBlob(core.GetPublicKeyToken()!), default, default);
        TypeReferenceHandle Core(string name) => metadata.AddTypeReference(runtime, metadata.GetOrAddString("System"), metadata.GetOrAddString(name));

        var code = new BlobBuilder();
        var bodies = new MethodBodyStreamEncoder(code);
        var ret = new InstructionEncoder(new BlobBuilder());
        ret.OpCode(ILOpCode.Ret);
        int body = bodies.AddMethodBody(ret);
        BlobHandle Signature(Action<BlobEncoder> write)
        {
            var blob = new BlobBuilder();
            write(new BlobEncoder(blob));
            return metadata.GetOrAddBlob(blob);
        }
        var integer = Signature(e => e.Field().Type().Int32());
        var nothing = Signature(e => e.MethodSignature().Parameters(0, r => r.Void(), _ => { }));
        var nothingOfThis = Signature(e => e.MethodSignature(isInstanceMethod: true).Parameters(0, r => r.Void(), _ => { }));

        metadata.AddTypeDefinition(default, default, metadata.GetOrAddString("<Module>"), default, MetadataTokens.FieldDefinitionHandle(1), MetadataTokens.MethodDefinitionHandle(1));
        EntityHandle up = Core(isValueType ? "ValueType" : "Object");
        if (!isValueType) up = Define("Superclass", up, superclass);
        Define("Derived", up, derived);

        var root = new MetadataRootBuilder(metadata);
        var pe = new BlobBuilder();
        new ManagedPEBuilder(new PEHeaderBuilder(imageCharacteristics: Characteristics.Dll | Characteristics.ExecutableImage), root, code).Serialize(pe);
        return pe.ToArray();

        TypeDefinitionHandle Define(string name, EntityHandle superclass, Shape shape)
        {
            var fields = MetadataTokens.FieldDefinitionHandle(metadata.GetRowCount(TableIndex.Field) + 1);
            var methods = MetadataTokens.MethodDefinitionHandle(metadata.GetRowCount(TableIndex.MethodDef) + 1);
            Fields(shape.InstanceFields, FieldAttributes.Public);
            Fields(shape.StaticFields, FieldAttributes.Public | FieldAttributes.Static);
            Fields(shape.Constants, FieldAttributes.Public | FieldAttributes.Static | FieldAttributes.Literal | FieldAttributes.HasDefault);
            Methods(shape.StaticMethods, "s", MethodAttributes.Public | MethodAttributes.Static, nothing);
            Methods(shape.NewVirtuals, "v", MethodAttributes.Public | MethodAttributes.Virtual | MethodAttributes.NewSlot | MethodAttributes.HideBySig, nothingOfThis);
            Methods(shape.Overrides, "v", MethodAttributes.Public | MethodAttributes.Virtual | MethodAttributes.HideBySig, nothingOfThis);
            var kind = isValueType ? TypeAttributes.Public | TypeAttributes.Sealed | TypeAttributes.SequentialLayout : TypeAttributes.Public;
            return metadata.AddTypeDefinition(kind, default, metadata.GetOrAddString(name), superclass, fields, methods);
        }

        void Fields(int count, FieldAttributes attributes)
        {
            for (int i = 0; i < count; i++)
            {
                var field = metadata.AddFieldDefinition(attributes, metadata.GetOrAddString("f"), integer);
                if ((attributes & FieldAttributes.Literal) != 0) metadata.AddConstant(field, 0);
            }
        }

        void Methods(int count, string name, MethodAttributes attributes, BlobHandle signature)
        {
            for (int i = 0; i < count; i++)
                metadata.AddMethodDefinition(attributes, MethodImplAttributes.IL, metadata.GetOrAddString(name + i), signature, body, MetadataTokens.ParameterHandle(1));
        }
    }
}
