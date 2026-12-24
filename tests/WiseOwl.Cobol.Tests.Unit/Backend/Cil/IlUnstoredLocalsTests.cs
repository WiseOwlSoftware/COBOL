using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>The scan the conformance host runs over every image an IL back end writes (<see cref="IlUnstoredLocals"/>, kb/Work PB8590) finds the local a method loads and never stores, and accepts one
/// stored after it is loaded and one whose address is taken: ILVerify accepts all three.</summary>
public sealed class IlUnstoredLocalsTests
{
    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void TheScan_NamesTheLocalNothingStores_AndNoOther(string writer)
    {
        IlModule module = IlFixtures.NewModule("Unstored", IlModuleKind.Library);
        var bcl = new IlFixtures.Bcl(module);
        IlTypeDef type = module.DefineType("Fixtures", "Unstored", TypeAttributes.Public | TypeAttributes.Abstract | TypeAttributes.Sealed, bcl.Object);
        IlFixtures.Method(type, "Planted", IlFixtures.Static(IlFixtures.I4), [], b =>
        {
            IlLocal stored = b.DeclareLocal(IlFixtures.I4, "stored"), unstored = b.DeclareLocal(IlFixtures.I4, "unstored");
            b.Emit(IlOp.Ldc_I4, 5);
            b.Emit(IlOp.Stloc, stored);
            b.Emit(IlOp.Ldloc, stored);
            b.Emit(IlOp.Ldloc, unstored);
            b.Emit(IlOp.Add);
            b.Emit(IlOp.Ret);
        });
        IlFixtures.Method(type, "Clean", IlFixtures.Static(IlFixtures.I4), [], b =>
        {
            IlLocal later = b.DeclareLocal(IlFixtures.I4, "later"), addressed = b.DeclareLocal(IlFixtures.I4, "addressed");
            b.Emit(IlOp.Ldloc, later);
            b.Emit(IlOp.Stloc, later);
            b.Emit(IlOp.Ldloca, addressed);
            b.Emit(IlOp.Pop);
            b.Emit(IlOp.Ldloc, addressed);
            b.Emit(IlOp.Ret);
        });
        byte[] image = Emitted.Write(Writers.Of(writer), module).Pe;
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(image)));
        Assert.Equal(["Unstored::Planted: local 1"], IlUnstoredLocals.Find(image));
    }
}
