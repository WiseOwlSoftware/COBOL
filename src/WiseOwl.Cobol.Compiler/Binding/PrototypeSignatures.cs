// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE ONE "same signature" TEST over two prototypes. The standard writes that sentence
/// TWICE, in adjacent syntax rules of one statement, over two carriers:
/// <list type="bullet">
/// <item>ISO §2023:14.9.39.3 SR20 — "The function-prototypes associated with identifier-12 and identifier-13 shall
/// have the same signature." (SET Format 8, function-pointer-assignment.)</item>
/// <item>ISO §2023:14.9.39.3 SR22 — "If identifier-7 references a restricted program-pointer, identifier-8 shall be
/// the predefined address NULL or shall reference a program-pointer and the program-prototypes associated with
/// identifier-7 and identifier-8 shall have the same signature." (SET Format 9.)</item>
/// </list>
/// The only difference is which namespace resolves the prototype NAME, which the caller has already done, so
/// the RULE is written here once. It is also the rule §2023:13.18.60.4 GR25/GR26 state as the carriers' standing
/// invariant, and §2023:14.8.2.3.2's "if either is a restricted pointer, both shall be restricted and of the same
/// type" screens the argument-passing edge of it.
/// <para><b>What "the same signature" means here, derived.</b> The standard's §3 terms do not define the word;
/// Annex D.9.3.2 does, informatively — "all explicit or implicit prototype information that exists for the
/// specified function is applicable to the function identified by the address". The prototype information a
/// COBOL prototype carries is its PROCEDURE DIVISION header: the positional USING formals (their descriptions
/// and their passing modes, §2023:14.8.2) and the RETURNING item (§2023:14.8.3, whose §2023:14.8.3.1 makes its very presence a
/// conformance fact — "if and only if"). So this compares exactly those, position by position, through
/// <see cref="OoConformance.SignatureDifference"/> — the ONE pair-mode relation over two descriptions
/// (<c>ActivationSignature.SignatureDifference</c>) that the override, IMPLEMENTS, interface and property-accessor
/// checks ask too, so a description rule cannot mean one thing here and another there — and, for an
/// alphanumeric group, through its subordinate entries as well (<c>SameDescription</c>).</para>
/// <para><b>A restricted pointer formal is described by the prototype its TO phrase NAMES.</b> §2023:8.13 makes
/// the signature "the description of the parameters", and the description of a formal <c>USAGE PROGRAM-POINTER TO Q1</c>
/// is that USAGE clause, whose TO phrase is compared by the prototype it names wherever the standard asks "the same …
/// USAGE clauses" (docs/CONFORMANCE.md D-RP1): a strong-group member of the same formal is compared so (§2023:8.5.3.1), and so
/// is the argument a caller passes BY REFERENCE (§2023:14.8.2.3.2: "If either is a restricted pointer, both shall be restricted
/// and of the same type"). Read any other way, §2023:13.7.3 SR2 would admit a prototype <c>USING TO Q1</c> for a definition
/// <c>USING TO Q2</c>, and every caller checked against the prototype would pass the definition a pointer its formal
/// refuses. A TYPED pointer formal is described by the type declaration it references as well (§2023:8.13's "type declarations
/// required for the description of parameters", <see cref="PointerTypeOf"/>), for the same reason. So "the same signature"
/// is a comparison of TEXT, with no fixed point to find: two prototypes that name each
/// other have two signatures (their formals name two prototypes), and a pointer restricted to one does not take the
/// address of a program of the other (§2023:14.9.39.3 SR22) — which is what keeps a call through it conforming.</para>
/// <para><b>Every prototype has a signature.</b> A prototype that took ISO §2023:12.3.8.4 GR10c — "the details are taken
/// from the external repository" — has the signature the repository entry records, decoded from the assembly that
/// publishes it (<c>RepositoryIndexCache</c>, DESIGN-external-repository §8.2), and a specifier no provider answers is
/// refused (REPO-1) and registers no prototype. So this comparison has no "unknown" arm: a caller that holds a NAME looks
/// it up first, and a name its tables do not hold was refused where it was declared.</para>
/// </summary>
internal static class PrototypeSignatures
{
    /// <summary>⛔ THE READING OF A TYPE DECLARATION IN A SIGNATURE: with its STRONG phrase and EXTERNAL clause, at every edition. A
    /// signature compares DESCRIPTIONS ("the same description", §2023:13.7.3 SR2), not types, and its identity
    /// (<see cref="Identity(bool, CalleeSignature)"/>) is the one canonical, group-independent text every compilation spells a
    /// pointer's content restriction with (DESIGN-external-repository §6.4), whatever edition compiled it. So the type keys and
    /// type relations a signature reads (<see cref="StrongTypeModel.TypeIdentityKey(DataItem)"/>, through the
    /// descriptions and the elementary layouts) are asked under the 2023 equivalence (§2023:8.5.3.1), whose conjunct keeps a
    /// strong and a weak declaration, or an external and a local one, two descriptions; the 2002 and 2014 equivalence, which lacks
    /// it (§2002:8.5.3 p6, §2014:8.5.3), is the "same type" of the conformance rules, which the binder asks under the
    /// compilation's own edition.</summary>
    private static readonly EditionInfo DescriptionReading = EditionInfo.Latest;

    /// <summary>True when the two prototypes have the same signature (see the type remarks for the derivation). A formal
    /// that is itself a restricted program- or function-pointer is compared by the prototype its TO phrase names
    /// (<see cref="NamedRestriction(DataItem)"/>), never by that prototype's own signature, so the
    /// comparison never recurses.</summary>
    public static bool Same(CalleeSignature a, CalleeSignature b) => FirstDifference(a, b) is null;

    /// <summary>True when two looked-up prototype signatures are both known and not <see cref="Same"/>. A side that is
    /// null names a prototype its tables do not hold — refused where it was declared — so the pair raises no signature
    /// fault of its own (one fault, one diagnostic). Every name-to-name signature screen of the SET, CALL and argument
    /// binders asks this (it lived on <c>StatementBinder</c>, a binder <see cref="ProgramPointerStore"/>
    /// cannot reach).</summary>
    public static bool Differ(CalleeSignature? a, CalleeSignature? b) => a is not null && b is not null && !Same(a, b);

    /// <summary>What is wrong with storing a program-pointer into another (<see cref="ProgramPointerStore"/>).</summary>
    public enum ProgramPointerStoreFault
    {
        /// <summary>The store conforms.</summary>
        None,
        /// <summary>The receiver is restricted and the sender is not: an unrestricted program-pointer is associated with no
        /// program-prototype, so the two cannot have the same signature (SR22; §2023:14.8.2.3.2 for the reference regime).</summary>
        ReceiverRestricted,
        /// <summary>The sender is restricted and the receiver is not. Only <see cref="ProgramPointerRegime.ByReference"/> asks
        /// it: §2023:14.8.2.3.2 GR4b's "both shall be restricted"; SR22 constrains only a restricted RECEIVER.</summary>
        SenderRestricted,
        /// <summary>Both are restricted and their program-prototypes do not have the same signature (SR22).</summary>
        SignaturesDiffer,
    }

    /// <summary>Which rule a program-pointer pair is held to.</summary>
    public enum ProgramPointerRegime
    {
        /// <summary>A SET statement (§2023:14.9.39.3 SR22) — and so an argument passed BY CONTENT or BY VALUE, which §2023:14.8.2.3.3
        /// GR2 conforms "as if a SET statement were performed … with the argument as the sending operand and the corresponding formal
        /// parameter as the receiving operand".</summary>
        Set,
        /// <summary>An argument passed BY REFERENCE (§2023:14.8.2.3.2 GR4b: "If either is a restricted pointer, both shall be restricted
        /// and of the same type"), which is symmetric where SET is not.</summary>
        ByReference,
    }

    /// <summary>⛔ THE ONE §2023:14.9.39.3 SR22 VERDICT OVER A (RECEIVING, SENDING) PROGRAM-POINTER PAIR: "If
    /// identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined address NULL or shall reference a
    /// program-pointer and the program-prototypes associated with identifier-7 and identifier-8 shall have the same signature." An
    /// UNRESTRICTED receiver meets no condition of it, so any program-pointer is stored; a restricted receiver needs a sender
    /// associated with a program-prototype of the same signature, and an unrestricted sender is associated with none. SET Format 9
    /// asks it of a pointer sender (<c>PointerStoreScreen.PointerAssignmentReason</c>) and of a program-address-identifier sender
    /// (<c>SetAddressBinder.BindSetProgramAddress</c>, whose §2023:8.4.3.13.4 GR3 prototype arm is restricted and whose literal-1 and
    /// identifier-1 arms are not), and an address-identifier argument asks it for the formal and the argument
    /// (<c>PtrBinder.AddressConformanceReason</c>) in the regime its passing mode selects. NULL is admitted by SR22 and never asked.
    /// <para>A side is "restricted" when it carries a program-prototype name; <paramref name="receiverSignature"/> and
    /// <paramref name="senderSignature"/> are the signatures of those prototypes, null for a side with none or whose name its tables
    /// do not hold (refused where it was declared, so it raises no second fault: <see cref="Differ"/>). The caller
    /// words the fault.</para></summary>
    public static ProgramPointerStoreFault ProgramPointerStore(ProgramPointerRegime regime,
        string? receiverPrototype, CalleeSignature? receiverSignature, string? senderPrototype, CalleeSignature? senderSignature) =>
        (receiverPrototype, senderPrototype) switch
        {
            (null, null) => ProgramPointerStoreFault.None,
            (not null, null) => ProgramPointerStoreFault.ReceiverRestricted,
            (null, not null) => regime is ProgramPointerRegime.ByReference ? ProgramPointerStoreFault.SenderRestricted : ProgramPointerStoreFault.None,
            _ => Differ(receiverSignature, senderSignature) ? ProgramPointerStoreFault.SignaturesDiffer : ProgramPointerStoreFault.None,
        };

    /// <summary>Where two signatures first differ, in the words a diagnostic names it with (<c>the number of USING
    /// formals</c>, <c>USING formal 2's description</c>, <c>the RETURNING item's description</c>), or null when they are
    /// <see cref="Same"/>: what <see cref="Same"/> reads and §2023:9.2's repository check (REPO-9) reports from
    /// (DESIGN-external-repository §9.2: "naming the entry and the first differing position").</summary>
    public static string? FirstDifference(CalleeSignature a, CalleeSignature b) => FirstMismatch(a, b)?.What;

    /// <summary>A first difference of two signatures: <paramref name="What"/> names it in a diagnostic's words, and
    /// <paramref name="Described"/> is the first signature's linkage item where the difference is between two
    /// descriptions, the entry a diagnostic stands at (§2023:13.7.3 SR2 speaks of the descriptions). It is null where the
    /// difference is one no data description entry states: the count of formals, a formal's mode or OPTIONAL phrase, or
    /// whether there is a RETURNING item.</summary>
    public readonly record struct Mismatch(string What, DataItem? Described = null);

    /// <summary>The ONE comparison of two signatures: their first <see cref="Mismatch"/>, or null.</summary>
    public static Mismatch? FirstMismatch(CalleeSignature a, CalleeSignature b)
    {
        if (a.Formals.Count != b.Formals.Count)
            return new($"the number of USING formals ({a.Formals.Count} and {b.Formals.Count})");
        for (int i = 0; i < a.Formals.Count; i++)
        {
            var (fa, fb) = (a.Formals[i], b.Formals[i]);
            // §2023:14.8.2's positional correspondence carries the MODE as well as the description: a BY VALUE formal
            // and a BY REFERENCE formal of identical description are different prototype information (§2023:14.2.3
            // GR10 copies one and aliases the other), and OPTIONAL changes §2023:14.8.2.1's required count.
            if (fa.ByValue != fb.ByValue) return new($"USING formal {i + 1}'s BY VALUE / BY REFERENCE");
            if (fa.Optional != fb.Optional) return new($"USING formal {i + 1}'s OPTIONAL");
            if (!SameDescription(fa.Item, fb.Item)) return new($"USING formal {i + 1}'s description", fa.Item);
        }
        // §2023:14.8.3.1 — a returning item is present "if and only if"; presence is half the fact, description the other.
        if ((a.Returning is null) != (b.Returning is null)) return new("the presence of a RETURNING item");
        return a.Returning is null || SameDescription(a.Returning, b.Returning!)
            ? null : new("the RETURNING item's description", a.Returning);
    }

    /// <summary>ISO §2023:13.7.3 SR2 — a prototype's formal parameter or returning item "shall match the description of
    /// the formal parameters and the returning item in the corresponding function definition or program
    /// definition", the description §2023:8.13 stores as the signature's "description of the parameters". Three parts:
    /// <list type="bullet">
    /// <item>the item's OWN description — <see cref="OoConformance.DescriptionDifference"/>, which asks its SYNCHRONIZED clause
    /// beside <see cref="OoConformance.SignatureDifference"/>, the ONE pair-mode relation
    /// (class and category, the clause identity, ANY LENGTH and the LOCALE identification, the object-reference phrases,
    /// the strong type, a variable-length group's matching information; a bit / national group is the elementary
    /// <c>PIC 1(m)</c> / <c>N(m)</c> item §2023:13.18.29.4 GR1b / GR2 b) treat it as, and an alphanumeric group is never
    /// an elementary item; a restricted program- or function-pointer is asked its USAGE clause, the TO phrase by the
    /// prototype it names);</item>
    /// <item>for a TYPED restricted pointer, the type declaration its TYPE clause references (<see cref="PointerTypeOf"/>):
    /// §2023:8.13's "type declarations required for the description of parameters", which §2023:14.8.2.3.2's BY REFERENCE "of the
    /// same type" reads and the pair-mode relation does not;</item>
    /// <item>for two groups that are NOT bit / national groups, their SUBORDINATE entries (row
    /// SR-13.7.3-2): such a group's data description entry carries no PICTURE, USAGE or length of its own, so what
    /// describes it is the entries subordinate to it.
    /// Before this half, <c>01 L-G. 05 PIC 9(2). 05 PIC X(2).</c> in a prototype and
    /// <c>01 L-G. 05 PIC X(2). 05 PIC 9(2).</c> in its definition compared equal by WIDTH alone, and the caller —
    /// checked against the prototype — handed the definition a group it reads with the fields swapped. The
    /// structure is compared by §2023:8.5.3.1's essential characteristics
    /// (<see cref="StrongTypeModel.SameElementaryLayout"/>: each elementary item at the same relative position,
    /// of the same length, with the same eight clauses), the standard's own statement of when two group
    /// descriptions describe the same data. A bit or national group is never asked it, opposite an elementary item OR
    /// another bit / national group: §2023:13.18.29.4 GR1b / GR2 b) make it the elementary <c>PIC 1(m)</c> /
    /// <c>N(m)</c> item and §2023:13.7.3 states nothing otherwise, so the first half's elementary pair is its whole
    /// description. ⛔ That is also what keeps this relation an EQUIVALENCE, which "the same signature" is (§2023:13.18.60.4
    /// GR25 bounds a restricted pointer's contents by it) and which its key, <see cref="SignatureKey"/>, relies on: were
    /// two bit groups of one length still compared by their subordinate split, the
    /// elementary <c>PIC 1(8)</c> would equal both a 4+4 and a 2+6 bit group while those two differed, and a SET
    /// between the 4+4 and the 2+6 pointer would be refused although two SETs through a <c>PIC 1(8)</c> pointer
    /// carry the same address there.</item>
    /// </list></summary>
    private static bool SameDescription(DataItem a, DataItem b) =>
        OoConformance.DescriptionDifference(a, b, "prototype's item", "definition's item", DescriptionReading) is null
        && TypeIdentityText.Same(PointerTypeOf(a), PointerTypeOf(b))
        && (!DescribedBySubordinates(a) || !DescribedBySubordinates(b) || StrongTypeModel.SameElementaryLayout(a, b, DescriptionReading));

    /// <summary>⛔ THE SIGNATURE'S OWN HALF OF A TYPED RESTRICTED POINTER FORMAL: the
    /// §2023:8.5.3.1 type identity of the type declaration its TYPE clause references (<c>ActivationDescription.PointerType</c>),
    /// null for an untyped one (a <c>FUNCTION-POINTER TO</c> entry, which no TYPEDEF rule governs). §2023:8.13 puts "type
    /// declarations required for the description of parameters and returning items" in the signature, and for a restricted
    /// pointer that declaration is a conformance fact: §2023:14.8.2.3.2 requires an argument passed BY REFERENCE to be "of the
    /// same type", which §2023:8.5.3.1 makes the same type-name. So a prototype <c>USING TYPE T1</c> and a definition
    /// <c>USING TYPE T9</c>, both <c>TO Q1</c>, are two signatures: read otherwise, a caller checked against the prototype
    /// would pass the definition a pointer of type T1 its formal of type T9 refuses (COBOL1688). It is compared here and not
    /// in the pair-mode relation (<see cref="OoConformance.SignatureDifference"/>), whose §2023:9.3.8.2.3 rules 3 / 6 list only
    /// the clauses; untyped opposite typed differs too, since a caller checked against an untyped formal may pass any
    /// type-name.</summary>
    private static string? PointerTypeOf(DataItem item) => ActivationDescriptions.Of(item, classes: null)?.PointerType;

    /// <summary>A group whose description is its subordinate entries' — the "is this a group operation?" test
    /// (<see cref="DataItem.IsAsIfElementary"/>'s remarks): a group that is not a bit / national group.</summary>
    private static bool DescribedBySubordinates(DataItem item) => item.IsPlainGroup;

    /// <summary>⛔ WHAT A RESTRICTED PROGRAM- OR FUNCTION-POINTER ITEM MAY CONTAIN — the one reader of
    /// <see cref="DataItem.PointerRestrictionIdentity"/>: the identity of its prototype's signature
    /// (<see cref="Identity(RestrictedPrototype)"/>, stamped by <see cref="StampContentRestrictions"/>), so two pointers
    /// restricted to differently named prototypes of ONE signature have equal identities (ISO §2023:13.18.60.4 GR25 / GR26: the
    /// pointer "shall contain only the predefined address NULL or the address of a program with the same signature"). A
    /// pointer no stamp reached names a prototype its unit's tables do not hold — refused where it was declared — and its
    /// identity is its TO phrase (<see cref="NamedRestriction(DataItem)"/>), which no signature identity
    /// (<see cref="CanonicalPrefix"/>) can equal. Null for an unrestricted pointer and for any other item. ⛔ It answers the
    /// SET relation's question only — §2023:14.9.39.3 SR20 / SR22, through <c>ActivationDescription.ContentRestriction</c>, and
    /// the rules that send to it. It is NOT the pointer's type, not its USAGE clause and not its description in a signature:
    /// §2023:14.8.2.3.2's "of the same type", §2023:9.3.6 3 e), §2023:14.8.3.3, the pair-mode checks of §2023:9.3.8.2.3, §2023:8.5.3.1's
    /// type-declaration equivalence and the signature graph itself (<see cref="Same"/>, §2023:13.7.3 SR2) compare the TO phrase by
    /// the prototype it names (<see cref="NamedRestriction(DataItem)"/>).</summary>
    public static string? SignatureRestriction(DataItem pointer) =>
        pointer.PointerRestrictionIdentity ?? NamedRestriction(pointer);

    /// <summary>Stamp each restricted program- or function-pointer of <paramref name="pointers"/> with what it may contain,
    /// the identity of the signature of the prototype it names (<see cref="DataItem.PointerRestrictionIdentity"/>, read by
    /// <see cref="SignatureRestriction"/>). Called once every pointer the identities read has its
    /// <see cref="DataItem.RestrictedPrototype"/> — by <c>BinderDriver.ResolvePointerRestrictions</c> for the group's forests,
    /// by <c>RepositoryCodec.Decode</c> for a decoded record's and by <c>CompilerTemps.ForAddress</c> for the temporary of an
    /// ADDRESS OF PROGRAM; a temporary described as another item has that item's (<c>DescriptionCopier</c>). The order the pointers are stamped in changes nothing:
    /// an identity reads its signature's <see cref="SignatureKey"/>, which describes a pointer formal by its TO phrase and
    /// never by a stamp (<c>SignatureIdentityDriftTests</c>).</summary>
    public static void StampContentRestrictions(IEnumerable<DataItem> pointers)
    {
        foreach (var pointer in pointers)
            if (pointer.RestrictedPrototype is { } prototype)
                pointer.PointerRestrictionIdentity = Identity(prototype);
    }

    /// <summary>⛔ THE TO PHRASE OF A RESTRICTED PROGRAM- OR FUNCTION-POINTER'S USAGE CLAUSE, AS AN IDENTITY:
    /// <c>TO</c> and the folded externalized name of the prototype it names — the written name for one the unit's
    /// tables do not hold. ISO §2023:9.3.6 match rule 3 e), §2023:14.8.2.3.2 rule 2 and §2023:14.8.3.3 ask "the same ... USAGE clauses",
    /// and §2023:8.5.3.1's equivalence the same of two type declarations' items: the standard lists the clause texts that match
    /// on meaning (currency strings, DECIMAL-POINT IS COMMA, the LOCALE phrase) and none for the TO phrase, so
    /// <c>TO P1</c> and <c>TO P2</c> are two USAGE clauses whatever the two prototypes' signatures, and a prototype whose
    /// details come from the external repository (§2023:12.3.8.4 GR10c) is a name as a group one is (docs/CONFORMANCE.md D-RP1). Null for an
    /// unrestricted pointer and for any other item. The phrase as the entry spells it is the description's reader text
    /// (<c>ActivationDescriptions.ElementaryClauses</c>).</summary>
    public static string? NamedRestriction(DataItem pointer) =>
        pointer.Pic is { RestrictedPrototypeName: { } name } ? NamedRestriction(pointer.RestrictedPrototype?.ExternalizedName ?? name) : null;

    /// <summary><see cref="NamedRestriction(DataItem)"/> for a prototype named <paramref name="externalizedName"/>.</summary>
    public static string NamedRestriction(string externalizedName) => "TO " + CobolNames.Fold(externalizedName);

    /// <summary>The two restrictions of a pointer to a named program prototype: <paramref name="Named"/>, its USAGE clause's
    /// TO phrase (<see cref="NamedRestriction(string)"/>, the identity rules'), and <paramref name="Content"/>, what it may
    /// contain (<see cref="SignatureRestriction"/>'s signature identity, the SET relation's) — for the unique program-pointer a
    /// program-address-identifier creates (§2023:8.4.3.13.4 GR3), which has no item to read them from.</summary>
    internal readonly record struct PrototypeRestriction(string Named, string Content);

    /// <summary>⛔ THE CANONICAL, GROUP-INDEPENDENT IDENTITY OF A PROTOTYPE'S SIGNATURE (DESIGN-external-repository §6.4):
    /// <c>SIG &lt;hex&gt;</c>, the SHA-256 of the prototype's namespace and its
    /// <see cref="SignatureKey"/>, followed by the key's LOCALE identifications. Two separately compiled groups that describe one signature therefore spell a pointer's
    /// content restriction with ONE string, which the run-time relations compare (§2023:13.18.60.4 GR25: "the address of a
    /// program with the same signature as that identified by the specified program-prototype-name"; GR26 its function
    /// twin). A pointer formal is written as its TO phrase, the prototype's folded externalized name (§2023:8.3.2.2: one name,
    /// one program in the run unit), so the key is a function of the signature's text alone and needs no graph. It must
    /// agree with <see cref="Same"/>: equal identities exactly when the signatures are the same, held by
    /// <c>SignatureIdentityDriftTests</c>.</summary>
    public static string Identity(RestrictedPrototype prototype) => Identity(prototype.Function, prototype.Signature);

    /// <summary><see cref="Identity(RestrictedPrototype)"/> of a program (<paramref name="function"/> false) or function
    /// prototype whose signature is <paramref name="signature"/>.</summary>
    /// <remarks>The LOCALE phrases' external identifications stand after the digest, not in it, because
    /// <see cref="TypeIdentityText.Same"/> compares them by a relation of their own.</remarks>
    public static string Identity(bool function, CalleeSignature signature)
    {
        string key = TypeIdentityText.WithoutLocales((function ? "FUNCTION" : "PROGRAM") + SignatureKey(signature), out string locales);
        return CanonicalPrefix + Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(key))) + locales;
    }

    /// <summary>The spelling every signature identity begins with (<see cref="Identity(bool, CalleeSignature)"/>).</summary>
    public const string CanonicalPrefix = "SIG ";

    /// <summary>⛔ <see cref="Same"/> AS A KEY: the text two signatures share exactly when they are the same — the formal
    /// count, each formal's mode (BY VALUE), OPTIONAL phrase and <see cref="DescriptionKey"/> by position, and the RETURNING
    /// item's presence and key (§2023:14.8.3.1's "if and only if"). Data-names and intermediate grouping are not in it (§2023:13.7.3
    /// SR2 matches descriptions, not names).</summary>
    public static string SignatureKey(CalleeSignature signature)
    {
        var key = new System.Text.StringBuilder();
        foreach (var f in signature.Formals)
            key.Append(f.ByValue ? "|VALUE " : "|REFERENCE ").Append(f.Optional ? "OPTIONAL " : "").Append(DescriptionKey(f.Item));
        return key.Append(signature.Returning is { } r ? "|RETURNING " + DescriptionKey(r) : "|NO RETURNING").ToString();
    }

    /// <summary>⛔ <see cref="SameDescription"/> AS A KEY, read from what the relation reads — the item's activation
    /// description (<c>ActivationDescriptions.Of</c>) by the arm <c>ActivationSignature.SignatureDifference</c> takes for it,
    /// and for a group that is not a bit or national group its elementary layout
    /// (<see cref="StrongTypeModel.ElementaryLayoutKey"/>):
    /// <list type="bullet">
    /// <item>an object reference — the kind, the folded class-name or interface-name, and the FACTORY and ONLY phrases
    /// (§2023:9.3.8.2.3 GR2; an ACTIVE-CLASS description its FACTORY phrase alone);</item>
    /// <item>a strongly-typed group — its §2023:8.5.3.1 type identity;</item>
    /// <item>a variable-length or an alphanumeric group — its shape and length (with the layout, which settles §2023:8.5.1.12's
    /// compatibility: two identical layouts are compatible);</item>
    /// <item>any other, a restricted class pointer included — ANY LENGTH, the category, its SYNCHRONIZED clause, the §2023:9.3.6 3 e) clause identity
    /// (a pointer's TO phrase by the prototype or type it names, never what it may contain), a typed
    /// restricted pointer's type declaration (<c>PointerTypeOf</c>, §2023:8.13) and the LOCALE external identification.</item>
    /// </list>
    /// The keys are compared by <see cref="TypeIdentityText.Same"/>, which compares the LOCALE identifications by §2023:8.5.3.1's relation.
    /// Two facts cannot key exactly, and both answer the relation's false of an item even against itself, so no two
    /// prototypes share a class through them: an item with no crossing form, and a group whose items cannot be placed — each
    /// keyed by its name.</summary>
    public static string DescriptionKey(DataItem item)
    {
        if (ActivationDescriptions.Of(item, classes: null) is not { } d) return "UNDESCRIBED " + item.CobolName;
        string own = d.Shape switch
        {
            ActivationShape.ObjectReference => ObjectKey(d),
            ActivationShape.StrongGroup => "TYPE " + d.StrongType,
            ActivationShape.VariableLengthGroup => "VARIABLE GROUP",
            ActivationShape.AlphanumericGroup => string.Create(System.Globalization.CultureInfo.InvariantCulture, $"GROUP {d.Positions}"),
            // A restricted class pointer by its USAGE clause's TO phrase (Clauses), as SignatureDifference compares it — never
            // by ContentRestriction, so a key never reads a stamp and no identity depends on another — and by the type
            // declaration a typed one references (PointerType, as SameDescription compares it).
            _ => (d.AnyLength ? "ANY LENGTH " : "") + d.Category + " " + d.Clauses
                 + (d.Aligned ? " ALIGNED" : "")
                 + (item.Synchronized is { } phrase ? " SYNCHRONIZED " + phrase : "")
                 + (d.PointerType is { } pointerType ? " POINTER-TYPE " + pointerType : "")
                 + (d.LocaleExternal is { } locale ? " LOCALE " + TypeIdentityText.LocaleBlock([(locale, d.LocaleFromLiteral, 1)]) : ""),
        };
        return DescribedBySubordinates(item) ? own + " LAYOUT" + StrongTypeModel.ElementaryLayoutKey(item) : own;
    }

    /// <summary>The key of an object reference's description: the kind, the folded class-name or interface-name, and the FACTORY and ONLY phrases (§2023:9.3.8.2.3 GR2; an ACTIVE-CLASS description its
    /// FACTORY phrase alone).</summary>
    public static string ObjectKey(ActivationDescription d) => "OBJECT " + (d.ObjectNameIsParameter ? "PARAMETER " : "") + d.ObjectKind switch
    {
        ObjectReferenceKind.Interface => "INTERFACE " + CobolNames.Fold(d.ObjectName ?? ""),
        ObjectReferenceKind.ObjectClass => "CLASS " + CobolNames.Fold(d.ObjectName ?? "")
            + (d.Factory ? " FACTORY" : "") + (d.Only ? " ONLY" : ""),
        ObjectReferenceKind.ActiveClass => "ACTIVE-CLASS" + (d.Factory ? " FACTORY" : ""),
        var kind => kind.ToString(),
    };
}
