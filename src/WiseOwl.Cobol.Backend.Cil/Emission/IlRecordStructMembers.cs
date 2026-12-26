// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>
/// The members C# synthesizes for a record struct (C# 10 record structs, the "Members of a record struct" rules; the Roslyn image of a published COBOL record is the
/// reference): a <see cref="TypeDeclKind.RecordStruct"/> states only its own members, and the IL emitter adds what the C# compiler adds, with Roslyn's names, flags,
/// attributes and bodies, so a host sees the same type whichever back end wrote it.
/// <list type="bullet">
/// <item><c>IEquatable&lt;T&gt;</c>, implemented by <c>bool Equals(T other)</c>: each instance field, in declaration order, compared by
/// <c>EqualityComparer&lt;F&gt;.Default.Equals</c>, the first unequal one answering false.</item>
/// <item><c>bool Equals(object obj)</c>: <c>obj is T</c> and <c>Equals((T)obj)</c>.</item>
/// <item><c>int GetHashCode()</c>: the fields' <c>EqualityComparer&lt;F&gt;.Default.GetHashCode</c>, each earlier sum multiplied by <c>-1521134295</c> before the next is added.</item>
/// <item><c>operator ==</c>, <c>left.Equals(right)</c>, and <c>operator !=</c>, <c>!(left == right)</c>.</item>
/// <item><c>string ToString()</c>: the type's name, <c>" { "</c>, the members <c>PrintMembers</c> appends and a space if it appended any, then <c>'}'</c>.</item>
/// <item><c>bool PrintMembers(StringBuilder builder)</c>, private: each public instance field and readable property, in declaration order, as <c>Name = value</c> separated by
/// <c>", "</c>; a value type's value by its own <c>ToString()</c> (a constrained call, no box), a reference's by <c>Append(object)</c>; true when it appended any.</item>
/// </list>
/// Each is <c>CompilerGenerated</c>; the instance ones are readonly members (<c>IsReadOnly</c>), since a record struct's synthesized members do not change the instance. A record
/// struct that declares a member with one of these names is refused with an exception: C# would synthesize the other members around it, and no record struct the
/// lowering makes needs that rule.
/// </summary>
internal sealed class IlRecordStructMembers(IlReferences refs, TypeDecl type, IlTypeDef def)
{
    /// <summary>The multiplier Roslyn's synthesized <c>GetHashCode</c> folds each field's hash with.</summary>
    private const int HashMultiplier = -1521134295;

    private static readonly string[] Synthesized = ["Equals", "GetHashCode", "ToString", "PrintMembers", "op_Equality", "op_Inequality"];

    private static IlType Bool => IlPrimitiveType.Of(IlPrimitive.Boolean);

    private static IlType Int => IlPrimitiveType.Of(IlPrimitive.Int32);

    private static IlType Str => IlPrimitiveType.Of(IlPrimitive.String);

    private static IlType Obj => IlPrimitiveType.Of(IlPrimitive.Object);

    /// <summary>Define the synthesized members of <paramref name="def"/>, the record struct <paramref name="type"/> declares, after its own members are defined.</summary>
    public static void Define(IlReferences refs, TypeDecl type, IlTypeDef def)
    {
        if (type.Kind != TypeDeclKind.RecordStruct) throw new IlModelException($"{type.Name} is a {type.Kind}, not a record struct");
        foreach (IlMethodDef declared in def.Methods)
            if (Synthesized.Contains(declared.Name))
                throw new IlModelException($"the record struct {type.Name} declares {declared.Name}, which the IL emitter synthesizes; a record struct that declares one is no shape the lowering makes");
        new IlRecordStructMembers(refs, type, def).Define();
    }

    private IlAttribute CompilerGenerated => new(refs.Imports.Method(RuntimeMembers.CompilerGeneratedAttribute.New), [], []);

    private IlAttribute IsReadOnly => new(refs.Imports.Method(RuntimeMembers.IsReadOnlyAttribute.New), [], []);

    private IlType StringBuilder => refs.Imports.Type(RuntimeMembers.Types.StringBuilder);

    private void Define()
    {
        IlFieldDef[] fields = [.. def.Fields.Where(static f => (f.Flags & FieldAttributes.Static) == 0)];
        def.AddInterface(refs.Imports.Type(RuntimeMembers.Types.IEquatable_1, def));
        // defined in the order Roslyn emits them, then given their bodies, which call one another
        const MethodAttributes Public = MethodAttributes.Public | MethodAttributes.HideBySig;
        const MethodAttributes Operator = Public | MethodAttributes.SpecialName | MethodAttributes.Static;
        IlMethodDef toString = Method("ToString", Public | MethodAttributes.Virtual, readOnly: true, new IlMethodSignature(true, Str, []), []);
        IlMethodDef printMembers = Method("PrintMembers", MethodAttributes.Private | MethodAttributes.HideBySig, readOnly: true,
            new IlMethodSignature(true, Bool, [StringBuilder]), ["builder"]);
        IlMethodDef inequality = Method("op_Inequality", Operator, readOnly: false, new IlMethodSignature(false, Bool, [def, def]), ["left", "right"]);
        IlMethodDef equality = Method("op_Equality", Operator, readOnly: false, new IlMethodSignature(false, Bool, [def, def]), ["left", "right"]);
        IlMethodDef getHashCode = Method("GetHashCode", Public | MethodAttributes.Virtual, readOnly: true, new IlMethodSignature(true, Int, []), []);
        IlMethodDef equalsObject = Method("Equals", Public | MethodAttributes.Virtual, readOnly: true, new IlMethodSignature(true, Bool, [Obj]), ["obj"]);
        // IEquatable<T>.Equals, implemented by name and signature (ECMA-335 II.12.2): a virtual final method in a new slot
        IlMethodDef equalsTyped = Method("Equals", Public | MethodAttributes.NewSlot | MethodAttributes.Virtual | MethodAttributes.Final, readOnly: true,
            new IlMethodSignature(true, Bool, [def]), ["other"]);

        Body(toString, b => ToStringBody(b, printMembers));
        Body(printMembers, PrintMembersBody);
        Body(inequality, b =>
        {
            b.EmitArgument(IlOp.Ldarg, 0);
            b.EmitArgument(IlOp.Ldarg, 1);
            b.Emit(IlOp.Call, equality);
            b.Emit(IlOp.Ldc_I4, 0);
            b.Emit(IlOp.Ceq);
            b.Emit(IlOp.Ret);
        });
        Body(equality, b =>
        {
            b.EmitArgument(IlOp.Ldarga, 0);
            b.EmitArgument(IlOp.Ldarg, 1);
            b.Emit(IlOp.Call, equalsTyped);
            b.Emit(IlOp.Ret);
        });
        Body(getHashCode, b => GetHashCodeBody(b, fields));
        Body(equalsObject, b =>
        {
            IlLabel no = b.DefineLabel();
            b.EmitArgument(IlOp.Ldarg, 1);
            b.Emit(IlOp.Isinst, def);
            b.Branch(IlOp.Brfalse, no);
            b.EmitArgument(IlOp.Ldarg, 0);
            b.EmitArgument(IlOp.Ldarg, 1);
            b.Emit(IlOp.Unbox_Any, def);
            b.Emit(IlOp.Call, equalsTyped);
            b.Emit(IlOp.Ret);
            b.MarkLabel(no);
            b.Emit(IlOp.Ldc_I4, 0);
            b.Emit(IlOp.Ret);
        });
        Body(equalsTyped, b => EqualsTypedBody(b, fields));
    }

    /// <summary>Define the method <paramref name="name"/>, attributed as Roslyn attributes a synthesized record member.</summary>
    private IlMethodDef Method(string name, MethodAttributes flags, bool readOnly, IlMethodSignature signature, ImmutableArray<string> parameters)
    {
        IlMethodDef made = def.DefineMethod(name, flags, signature, parameters);
        if (readOnly) made.AddAttribute(IsReadOnly);
        made.AddAttribute(CompilerGenerated);
        return made;
    }

    /// <summary>Give <paramref name="method"/> the body <paramref name="write"/> writes.</summary>
    private static void Body(IlMethodDef method, Action<IlBodyBuilder> write)
    {
        var b = new IlBodyBuilder();
        write(b);
        method.Body = b.Build(method.Signature);
    }

    /// <summary><c>EqualityComparer&lt;F&gt;.Default</c>'s <paramref name="member"/>, for the field type <paramref name="fieldType"/>.</summary>
    private IlMethod Comparer(MemberEntry member, IlType fieldType) => refs.Imports.Method(member, [fieldType]);

    private void EqualsTypedBody(IlBodyBuilder b, IlFieldDef[] fields)
    {
        if (fields.Length == 0)
        {
            b.Emit(IlOp.Ldc_I4, 1);
            b.Emit(IlOp.Ret);
            return;
        }
        IlLabel no = b.DefineLabel();
        for (int i = 0; i < fields.Length; i++)
        {
            IlFieldDef f = fields[i];
            b.Emit(IlOp.Call, Comparer(RuntimeMembers.EqualityComparer_1.get_Default, f.FieldType));
            b.EmitArgument(IlOp.Ldarg, 0);
            b.Emit(IlOp.Ldfld, f);
            b.EmitArgument(IlOp.Ldarg, 1);
            b.Emit(IlOp.Ldfld, f);
            b.Emit(IlOp.Callvirt, Comparer(RuntimeMembers.EqualityComparer_1.Equals_, f.FieldType));
            if (i < fields.Length - 1) b.Branch(IlOp.Brfalse, no);
        }
        b.Emit(IlOp.Ret);
        b.MarkLabel(no);
        b.Emit(IlOp.Ldc_I4, 0);
        b.Emit(IlOp.Ret);
    }

    private void GetHashCodeBody(IlBodyBuilder b, IlFieldDef[] fields)
    {
        if (fields.Length == 0) b.Emit(IlOp.Ldc_I4, 0);
        for (int i = 0; i < fields.Length; i++)
        {
            IlFieldDef f = fields[i];
            if (i > 0)
            {
                b.Emit(IlOp.Ldc_I4, HashMultiplier);
                b.Emit(IlOp.Mul);
            }
            b.Emit(IlOp.Call, Comparer(RuntimeMembers.EqualityComparer_1.get_Default, f.FieldType));
            b.EmitArgument(IlOp.Ldarg, 0);
            b.Emit(IlOp.Ldfld, f);
            b.Emit(IlOp.Callvirt, Comparer(RuntimeMembers.EqualityComparer_1.GetHashCode_, f.FieldType));
            if (i > 0) b.Emit(IlOp.Add);
        }
        b.Emit(IlOp.Ret);
    }

    private void ToStringBody(IlBodyBuilder b, IlMethodDef printMembers)
    {
        IlLocal builder = b.DeclareLocal(StringBuilder);
        IlLabel close = b.DefineLabel();
        b.Emit(IlOp.Newobj, refs.Imports.Method(RuntimeMembers.StringBuilder.New_None));
        b.Emit(IlOp.Stloc, builder);
        AppendString(b, builder, type.Name);
        AppendString(b, builder, " { ");
        b.EmitArgument(IlOp.Ldarg, 0);
        b.Emit(IlOp.Ldloc, builder);
        b.Emit(IlOp.Call, printMembers);
        b.Branch(IlOp.Brfalse, close);
        AppendChar(b, builder, ' ');
        b.MarkLabel(close);
        AppendChar(b, builder, '}');
        b.Emit(IlOp.Ldloc, builder);
        b.Emit(IlOp.Callvirt, refs.Imports.Method(RuntimeMembers.Object.ToString_));
        b.Emit(IlOp.Ret);
    }

    private void AppendString(IlBodyBuilder b, IlLocal builder, string text)
    {
        b.Emit(IlOp.Ldloc, builder);
        b.Emit(IlOp.Ldstr, text);
        b.Emit(IlOp.Callvirt, refs.Imports.Method(RuntimeMembers.StringBuilder.Append_String));
        b.Emit(IlOp.Pop);
    }

    private void AppendChar(IlBodyBuilder b, IlLocal builder, char c)
    {
        b.Emit(IlOp.Ldloc, builder);
        b.Emit(IlOp.Ldc_I4, c);
        b.Emit(IlOp.Callvirt, refs.Imports.Method(RuntimeMembers.StringBuilder.Append_Char));
        b.Emit(IlOp.Pop);
    }

    /// <summary>The public instance fields and readable properties, in the order the declaration holds them, each with how its value is loaded onto the stack from <c>this</c>.</summary>
    private IEnumerable<(string Name, IlType Type, Action<IlBodyBuilder> Load)> Printed()
    {
        // each field and property by its name, once: a COBOL record is a record struct of hundreds of members, and a search of them per member is quadratic
        Dictionary<string, IlFieldDef> fields = def.Fields.ToDictionary(static d => d.Name, StringComparer.Ordinal);
        Dictionary<string, IlPropertyDef> properties = def.Properties.ToDictionary(static p => p.Name, StringComparer.Ordinal);
        foreach (EmitMember member in type.Members)
            switch (member)
            {
                case FieldDecl { IsStatic: false, Visibility: Visibility.Public } f:
                    IlFieldDef field = fields[f.Name];
                    yield return (f.Name, field.FieldType, b => { b.EmitArgument(IlOp.Ldarg, 0); b.Emit(IlOp.Ldfld, field); });
                    break;
                case AutoPropertyDecl { IsStatic: false, Visibility: Visibility.Public } a:
                    yield return Property(properties[a.Name]);
                    break;
                case PropertyDecl { IsStatic: false, Visibility: Visibility.Public, ExplicitInterface: null } p:
                    yield return Property(properties[p.Name]);
                    break;
            }
    }

    private static (string, IlType, Action<IlBodyBuilder>) Property(IlPropertyDef property)
    {
        return (property.Name, property.PropertyType, b => { b.EmitArgument(IlOp.Ldarg, 0); b.Emit(IlOp.Call, property.Getter); });
    }

    private void PrintMembersBody(IlBodyBuilder b)
    {
        bool any = false;
        foreach ((string name, IlType memberType, Action<IlBodyBuilder> load) in Printed())
        {
            b.EmitArgument(IlOp.Ldarg, 1);
            b.Emit(IlOp.Ldstr, (any ? ", " : "") + name + " = ");
            b.Emit(IlOp.Callvirt, refs.Imports.Method(RuntimeMembers.StringBuilder.Append_String));
            b.Emit(IlOp.Pop);
            b.EmitArgument(IlOp.Ldarg, 1);
            load(b);
            if (memberType.IsValueType)
            {
                // a value's own ToString, through a constrained call on a copy (ECMA-335 III.2.1), as Roslyn writes it: no box
                IlLocal copy = b.DeclareLocal(memberType);
                b.Emit(IlOp.Stloc, copy);
                b.Emit(IlOp.Ldloca, copy);
                b.Emit(IlOp.Constrained, memberType);
                b.Emit(IlOp.Callvirt, refs.Imports.Method(RuntimeMembers.Object.ToString_));
                b.Emit(IlOp.Callvirt, refs.Imports.Method(RuntimeMembers.StringBuilder.Append_String));
            }
            else
                b.Emit(IlOp.Callvirt, refs.Imports.Method(RuntimeMembers.StringBuilder.Append_Object));
            b.Emit(IlOp.Pop);
            any = true;
        }
        b.Emit(IlOp.Ldc_I4, any ? 1 : 0);
        b.Emit(IlOp.Ret);
    }
}
