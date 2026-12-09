// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ A NUMERIC ITEM'S RUNTIME <c>NumProfile</c> AS ONE EMIT-TREE NODE (kb/Work PB6882, plan r2 section 4.2 P2 step 2a, the leaves first). <see cref="PicInfo.ProfileValues"/> is the one statement of the members a
/// profile states and their values; this is its node form, <c>new NumProfile { Digits = 5, … }</c>: an <see cref="ObjectInit"/> over the struct's default construction, one <see cref="PropertyInit"/> of a
/// <see cref="Constant"/> per member, each typed by the property it sets (an enum member is the runtime's enum, never an integer in disguise). A caller that still composes text takes the node through
/// <see cref="EmitHole.Text"/> (decision 1), so a profile is no text a second copy of the member list could drift from. A member <c>ProfileValues</c> states that this does not map fails the lookup loudly,
/// and <c>NumProfileStatementDriftTests</c> holds every init member of <c>NumProfile</c> to that list.
/// </summary>
internal static class NumProfileTree
{
    /// <summary>The profile node of <paramref name="pic"/> under the program's over-punch convention <paramref name="signEncoding"/>; its family is the item's (zoned for USAGE DISPLAY, floating for a float, binary and packed otherwise).</summary>
    public static EmitExpr Of(PicInfo pic, SignEncoding signEncoding)
    {
        var b = new EmitBuilder();
        using var family = b.Family(pic.IsFloat ? EmitFamily.FloatingData : pic.Usage is Usage.Display ? EmitFamily.ZonedIntegerData : EmitFamily.BinaryPackedData);
        var type = RuntimeRefs.Types.NumProfile;
        var inits = ImmutableArray.CreateBuilder<MemberInit>();
        foreach (var (member, value) in pic.ProfileValues(signEncoding))
        {
            var property = Properties[member];
            object constant = property.Type is RuntimeType enumType && value is Enum e ? Convert.ChangeType(e, Enum.GetUnderlyingType(e.GetType()), System.Globalization.CultureInfo.InvariantCulture) : value;
            inits.Add(b.PropertyInit(property, b.Constant(property.Type, constant)));
        }
        return b.ObjectInit(b.New(new CtorRef(type, [], [], false)), inits.ToImmutable());
    }

    /// <summary>The property each member <see cref="PicInfo.ProfileValues"/> names sets. A member it states that is not here fails the lookup (<see cref="KeyNotFoundException"/> names it), which is how a new member of the list reaches this
    /// map: <c>NumProfileStatementDriftTests</c> holds the list to the runtime's init members, and a profile of any item states them all.</summary>
    private static readonly Dictionary<string, PropertyRef> Properties = new()
    {
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.Digits)] = RuntimeRefs.NumProfile.Digits,
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.FractionDigits)] = RuntimeRefs.NumProfile.FractionDigits,
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.Signed)] = RuntimeRefs.NumProfile.Signed,
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.SignKind)] = RuntimeRefs.NumProfile.SignKind,
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.Truncation)] = RuntimeRefs.NumProfile.Truncation,
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.ByteForm)] = RuntimeRefs.NumProfile.ByteForm,
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.StorageLength)] = RuntimeRefs.NumProfile.StorageLength,
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.FloatLittleEndian)] = RuntimeRefs.NumProfile.FloatLittleEndian,
        [nameof(WiseOwl.Cobol.Runtime.NumProfile.SignEncoding)] = RuntimeRefs.NumProfile.SignEncoding,
    };
}
