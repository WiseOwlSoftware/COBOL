// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Runtime.Loader;
using WiseOwl.Cobol.Compiler.Backend;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A PUBLISHED RECORD BEHAVES AS A RECORD STRUCT WHICHEVER BACK END WROTE IT (the IL printer's <c>IlRecordStructMembers</c>; C# 10 record structs, "Members of a record
/// struct"). The host entry of <see cref="CilWitnesses.PublishedGroup"/> publishes G as <c>G_Record</c>, whose members A (PIC 9) and B (PIC X(2)) are auto-properties. Read from
/// the image <c>1AB</c>, the record prints as C# prints a record struct, <c>G_Record { A = 1, B = AB }</c>; two records read from the same image are equal by <c>Equals</c>,
/// by <c>Equals(object)</c> and by <c>==</c>, and hash alike; a record read from <c>2AB</c> is unequal by each. The hash is the same in every image, since each folds the same
/// fields by the same rule in the same process.
/// </summary>
public sealed class CilRecordStructTests
{
    [Fact]
    public void APublishedRecord_PrintsComparesAndHashes_AsARecordStruct_UnderEveryBackEnd()
    {
        CilWitness.WithEach(CilWitnesses.PublishedGroup, CilWitness.All, compilations =>
        {
            var hashes = new List<int>();
            foreach (CilCompilation c in compilations)
            {
                Assert.True(c.Result.Success, CilWitness.Describe(c));
                string who = BackendNames.Of(c.Backend);
                var context = new AssemblyLoadContext($"record-{who}", isCollectible: true);
                try
                {
                    using var image = new MemoryStream(File.ReadAllBytes(c.Dll));   // from bytes, so the scratch directory's file stays deletable
                    Assembly assembly = context.LoadFromStream(image);
                    Type record = assembly.GetTypes().Single(t => t.Name == "G_Record");
                    MethodInfo fromImage = record.GetMethod("FromImage", BindingFlags.Public | BindingFlags.Static)!;
                    object one = fromImage.Invoke(null, ["1AB"])!, same = fromImage.Invoke(null, ["1AB"])!, other = fromImage.Invoke(null, ["2AB"])!;

                    Assert.Equal("G_Record { A = 1, B = AB }", one.ToString());
                    Assert.True(typeof(IEquatable<>).MakeGenericType(record).IsAssignableFrom(record), $"{who}: G_Record is not IEquatable<G_Record>");
                    MethodInfo equalsTyped = record.GetMethod("Equals", [record])!;
                    MethodInfo equality = record.GetMethod("op_Equality", BindingFlags.Public | BindingFlags.Static)!;
                    MethodInfo inequality = record.GetMethod("op_Inequality", BindingFlags.Public | BindingFlags.Static)!;
                    Assert.Equal((true, true, true, false), ((bool)equalsTyped.Invoke(one, [same])!, one.Equals(same), (bool)equality.Invoke(null, [one, same])!,
                        (bool)inequality.Invoke(null, [one, same])!));
                    Assert.Equal((false, false, false, true), ((bool)equalsTyped.Invoke(one, [other])!, one.Equals(other), (bool)equality.Invoke(null, [one, other])!,
                        (bool)inequality.Invoke(null, [one, other])!));
                    Assert.False(one.Equals("1AB"), $"{who}: a record equals a string");
                    Assert.Equal(one.GetHashCode(), same.GetHashCode());
                    hashes.Add(one.GetHashCode());
                }
                finally
                {
                    context.Unload();
                }
            }
            Assert.True(hashes.Distinct().Count() == 1, $"the back ends hash the same record differently: {string.Join(", ", hashes)}");
        });
    }
}
