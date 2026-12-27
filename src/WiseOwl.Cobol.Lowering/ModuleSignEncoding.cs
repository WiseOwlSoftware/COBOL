// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// Whether a module reads or writes an operational sign by its <c>--sign-encoding</c> (<see cref="ModuleRepresentation"/>), asked of the
/// module's own tree: a <c>NumProfile</c> of a signed character-form item whose sign shares a position with a digit, whoever declares the item (the
/// module's data, a file's record plan, a report's counter, the record of a CALL's literal, a formal of an imported method), or a call that is given the encoding. The one
/// answer the module's repository record and its registration both state, so a data description that no code reads and code that no
/// data description announces are both told truly.
/// </summary>
internal static class ModuleSignEncoding
{
    /// <summary><paramref name="encoding"/> when <paramref name="types"/>, the module's emitted types, use it, else null.</summary>
    public static SignEncoding? Of(IEnumerable<TypeDecl> types, SignEncoding encoding)
    {
        bool used = false;
        foreach (var type in types)
        {
            if (used) break;
            EmitWalk.Walk(type, node =>
            {
                // a NumProfile states the encoding as one of its members, so its members are not walked: that constant counts only when the profile is overpunched
                if (node is ObjectInit { New.Type: RuntimeType profile } init && profile == RuntimeRefs.Types.NumProfile)
                {
                    used |= IsOverpunched(init);
                    return false;
                }
                used |= node is Constant { ConstantType: RuntimeType type } && type == RuntimeRefs.Types.SignEncoding;
                return !used;
            });
        }
        return used ? encoding : null;
    }

    private static bool IsOverpunched(ObjectInit profile)
    {
        bool signed = false, zoned = false, fused = false;
        foreach (var init in profile.Inits)
            if (init is PropertyInit { Value: Constant { Value: var value } } property)
                if (property.Property == RuntimeRefs.NumProfile.Signed) signed = value is true;
                else if (property.Property == RuntimeRefs.NumProfile.ByteForm) zoned = value is (int)NumericByteForm.Zoned;
                else if (property.Property == RuntimeRefs.NumProfile.SignKind) fused = value is (int)NumericSign.TrailingOverpunch or (int)NumericSign.LeadingOverpunch;
        return signed && zoned && fused;
    }
}
