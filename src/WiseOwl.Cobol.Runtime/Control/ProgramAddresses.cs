// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The addresses of a run unit's programs and functions: a program-address-identifier (§2023:8.4.3.13), a function-address-identifier
/// (§2023:8.4.3.12), what each is where the runtime system cannot locate the element, and the signature an address held by a function-pointer has to
/// have (§2023:13.18.60.4 GR26). <see cref="ProgramTable"/> owns the one instance and activates what an address names.
/// </summary>
[GeneratedCodeCallable]
public sealed class ProgramAddresses
{
    private readonly ProgramCatalog _catalog;
    private readonly SiblingModuleProbe _probe;
    private readonly ExceptionEngine _exceptions;

    internal ProgramAddresses(ProgramCatalog catalog, SiblingModuleProbe probe, ExceptionEngine exceptions)
    {
        _catalog = catalog;
        _probe = probe;
        _exceptions = exceptions;
    }

    /// <summary>Resolve a program-address-identifier's ENTRY operand (ISO §2023:8.4.3.13): locate the outermost
    /// program <paramref name="name"/> names (GR1/GR2, "the address is that of the outermost program
    /// identified by the externalized program-name"; the §2023:8.4.6.3 SR3 outermost-program scope, including the separately-
    /// compiled sibling-module probe). Not locatable → GR4: <paramref name="notFound"/> is set (the emitted
    /// site raises EC-PROGRAM-NOT-FOUND per its checking state) and the result is the NULL program address.
    /// The returned pointer carries the canonical registered name, so pointer equality (§2023:8.8.4.2.16) holds
    /// across differently-cased ENTRY spellings.</summary>
    /// <param name="name">The name the ADDRESS OF phrase gives, by literal, identifier or word.</param>
    /// <param name="notFound">Whether no such element can be located.</param>
    [GeneratedCodeCallable]
    public ProgramPointer EntryOf(string name, out bool notFound)
    {
        // GR1/GR2 name the externalized program-name explicitly, so this matches (and the pointer carries)
        // ProgramNode.CallName (identical to Name for a program with no AS phrase).
        string target = ExternalizedNames.Form(name);
        var located = _catalog.Outermost(target, function: false) ?? _probe.Outermost(target, wantFunction: false);
        notFound = located is null;
        if (located is not null) return new ProgramPointer(located.CallName);
        return ProgramPointer.Null;   // §2023:8.4.3.13.4 GR4: the value is the predefined address NULL
    }

    /// <summary>Resolve a function-address-identifier (ISO §2023:8.4.3.12, <c>ADDRESS OF FUNCTION</c>): locate the
    /// function <paramref name="name"/> names, §2023:8.4.3.12.4 GR2, "For a COBOL function, the address is that of
    /// the function identified by the externalized function-name in its FUNCTION-ID paragraph", which is
    /// <c>ProgramNode.CallName</c> on a FUNCTION-ID node. Not locatable → GR4: "If the runtime system
    /// cannot locate the function, the EC-FUNCTION-NOT-FOUND exception condition is set to exist and the value
    /// of the address-identifier is the predefined address NULL": <paramref name="notFound"/> is set and the
    /// result is <see cref="FunctionPointer.Null"/>.
    /// <para>The PROGRAM twin of <see cref="EntryOf"/>, deliberately written to the same shape over the same
    /// <c>Outermost</c> lookup and the same separately-compiled sibling-module probe (§2023:8.4.6.6 scopes the NAME, and a
    /// separately compiled function definition is found exactly as a separately compiled program is). The one
    /// difference is the <see cref="ProgramNode.IsFunction"/> discriminator, which §2023:8.4.6.3's first paragraph requires
    /// in both directions: a function-name is not a program-name, so ENTRY must not see a function and this must
    /// not see a program. Function definitions are not nested (§2023:9.4 / §2023:10.6), so the <c>ParentPath is null</c>
    /// screen the program twin needs is not written here: a FUNCTION-ID unit is always a source element.</para>
    /// </summary>
    /// <param name="name">The name the ADDRESS OF phrase gives, by literal, identifier or word.</param>
    /// <param name="notFound">Whether no such element can be located.</param>
    [GeneratedCodeCallable]
    public FunctionPointer FunctionAddressOf(string name, out bool notFound)
    {
        string target = ExternalizedNames.Form(name);
        var located = _catalog.Outermost(target, function: true) ?? _probe.Outermost(target, wantFunction: true);
        notFound = located is null;
        if (located is not null) return new FunctionPointer(located.CallName);
        return FunctionPointer.Null;   // §2023:8.4.3.12.4 GR4: the value is the predefined address NULL
    }

    /// <summary>The run-time half of the function-pointer signature invariant (ISO §2023:13.18.60.4 GR26, "A
    /// function-pointer shall contain only the predefined address NULL or the address of a function with the same
    /// signature as that identified by the specified function-prototype-name-1"), enforced statement by statement
    /// by §2023:14.9.39.4 GR14: true when <paramref name="p"/> is NULL (GR26's first alternative) or addresses a
    /// registered function whose signature is <paramref name="signature"/>, or any registered function when that is null
    /// (no prototype is known).
    /// <para>The two signatures are the identities the compiler gives them
    /// (<see cref="ActivationDescription.ContentRestriction"/>), compared as every activation relation compares them, so a function
    /// located by the content of a data item (§2023:8.4.3.12.4 GR1a) and a pointer whose positions a program wrote as storage meet the
    /// rule that §2023:14.9.39.3 SR20 states of two prototypes.</para></summary>
    /// <param name="p">The function-pointer's content.</param>
    /// <param name="signature">The signature of the prototype the pointer is described with.</param>
    [GeneratedCodeCallable]
    public bool FunctionSignatureMatches(FunctionPointer p, string? signature)
    {
        if (p.IsNull) return true;   // §2023:13.18.60.4 GR26: NULL is always an admissible content
        return _catalog.Outermost(p.Name!, function: true) is { } n   // an address no registration backs is not "the address of a function … with the same signature"
            && (signature is null || TypeIdentityText.Same(n.Signature, signature, ConformanceClauses.InForce));
    }

    /// <summary>The identity of the signature of the function <paramref name="p"/> addresses, or null when it addresses none.</summary>
    internal string? SignatureOf(FunctionPointer p) => p.IsNull ? null : _catalog.Outermost(p.Name!, function: true)?.Signature;

    /// <summary>A §2023:8.4.3.13 program-address-identifier evaluated as a CALL argument (ISO §2023:14.9.4.3 SR3), <see cref="EntryOf"/>, with §2023:8.4.3.13.4 GR4's miss delivered the way §2023:14.9.4.4 GR3a requires of an
    /// argument: "identifier-2 … [is] evaluated … at the beginning of the execution of the CALL statement. If an
    /// exception condition exists, no program is called and execution proceeds as specified in General rule 3h."
    /// With EC-PROGRAM-NOT-FOUND checking enabled (<paramref name="checkNotFound"/>, the CALL statement's own
    /// compile-time TURN state) the miss is raised as the CALL's own pre-transfer failure, thrown while the
    /// argument array is built, before the registry is entered, so the CALL site's GR3h arms take it exactly as
    /// they take its locate failure. Unchecked, the condition is not raised (§2023:14.6.13.1.4) and the argument is
    /// GR4's predefined address NULL.</summary>
    /// <param name="name">The name the ADDRESS OF phrase gives, by literal, identifier or word.</param>
    /// <param name="checkNotFound">Whether checking for the not-found condition is on at the statement.</param>
    [GeneratedCodeCallable]
    public ProgramPointer EntryOfArgument(string name, bool checkNotFound)
    {
        var p = EntryOf(name, out bool notFound);
        if (notFound && checkNotFound)
            throw new CobolCallException(
                $"{AddressNotLocated(name, function: false)} (ISO §2023:8.4.3.13.4 GR4 — "
                + "EC-PROGRAM-NOT-FOUND; §2023:14.9.4.4 GR3a — no program is called)", "EC-PROGRAM-NOT-FOUND");
        return p;
    }

    /// <summary>A §2023:8.4.3.13 program-address-identifier evaluated as an ordinary operand, a relation-condition
    /// operand (§2023:8.8.4.2.2 Format 3) or an INVOKE argument (§2023:14.9.23.3 SR9/SR19). §2023:8.4.3.13.4 GR4:
    /// "If the runtime system cannot locate the program, the EC-PROGRAM-NOT-FOUND exception condition is set to
    /// exist and the value of the address-identifier is the predefined address NULL." EC-PROGRAM-NOT-FOUND is a
    /// fatal condition (Table 13), so with its checking enabled (<paramref name="checkNotFound"/>, the carrying
    /// statement's compile-time TURN state) the miss is raised the way every in-expression fatal condition is, the
    /// last-exception status set, then the fatal throw the statement guard selects a USE declarative for. Unchecked,
    /// the condition is not raised (§2023:14.6.13.1.4) and the value is GR4's NULL. The CALL argument has its own
    /// <see cref="EntryOfArgument"/>, because §2023:14.9.4.4 GR3a/GR3h make the miss the CALL's pre-transfer failure.</summary>
    /// <param name="name">The name the ADDRESS OF phrase gives, by literal, identifier or word.</param>
    /// <param name="checkNotFound">Whether checking for the not-found condition is on at the statement.</param>
    [GeneratedCodeCallable]
    public ProgramPointer EntryOfOperand(string name, bool checkNotFound)
    {
        var p = EntryOf(name, out bool notFound);
        if (notFound && checkNotFound)
        {
            string detail = $"{AddressNotLocated(name, function: false)} (ISO §2023:8.4.3.13.4 GR4)";
            _exceptions.Set("EC-PROGRAM-NOT-FOUND", fatal: true);
            throw new CobolFatalException("EC-PROGRAM-NOT-FOUND", detail);
        }
        return p;
    }

    /// <summary>The one wording of a miss on an address-identifier, probe reason included: the emitted
    /// <c>SET … TO ENTRY</c> / <c>ADDRESS OF FUNCTION</c> raise sites build their fatal reason from it, exactly as the
    /// CALL-argument and operand arms above do.</summary>
    /// <param name="name">The name the ADDRESS OF phrase gives, by literal, identifier or word.</param>
    /// <param name="function">Whether the address asked for is a function's and not a program's.</param>
    [GeneratedCodeCallable]
    public string AddressNotLocated(string name, bool function)
        => _probe.AddressNotLocated(name, function);

    /// <summary>A §2023:8.4.3.12 function-address-identifier evaluated as a CALL argument, the twin of <see cref="EntryOfArgument"/>:
    /// §2023:8.4.3.12.4 GR4's miss, with EC-FUNCTION-NOT-FOUND checking enabled (<paramref name="checkNotFound"/>), is the CALL's own
    /// pre-transfer failure (§2023:14.9.4.4 GR3a), and the predefined address NULL when it is not.</summary>
    /// <param name="name">The name the ADDRESS OF phrase gives, by literal, identifier or word.</param>
    /// <param name="checkNotFound">Whether checking for the not-found condition is on at the statement.</param>
    [GeneratedCodeCallable]
    public FunctionPointer FunctionAddressOfArgument(string name, bool checkNotFound)
    {
        var p = FunctionAddressOf(name, out bool notFound);
        if (notFound && checkNotFound)
            throw new CobolCallException(
                $"{AddressNotLocated(name, function: true)} (ISO §2023:8.4.3.12.4 GR4 — "
                + "EC-FUNCTION-NOT-FOUND; §2023:14.9.4.4 GR3a — no program is called)", "EC-FUNCTION-NOT-FOUND");
        return p;
    }

    /// <summary>A §2023:8.4.3.12 function-address-identifier evaluated as an ordinary operand, the twin of <see cref="EntryOfOperand"/>:
    /// §2023:8.4.3.12.4 GR4's EC-FUNCTION-NOT-FOUND is fatal (Table 13), raised where its checking is enabled
    /// (<paramref name="checkNotFound"/>); unchecked, the value is GR4's NULL.</summary>
    /// <param name="name">The name the ADDRESS OF phrase gives, by literal, identifier or word.</param>
    /// <param name="checkNotFound">Whether checking for the not-found condition is on at the statement.</param>
    [GeneratedCodeCallable]
    public FunctionPointer FunctionAddressOfOperand(string name, bool checkNotFound)
    {
        var p = FunctionAddressOf(name, out bool notFound);
        if (notFound && checkNotFound)
        {
            string detail = $"{AddressNotLocated(name, function: true)} (ISO §2023:8.4.3.12.4 GR4)";
            _exceptions.Set("EC-FUNCTION-NOT-FOUND", fatal: true);
            throw new CobolFatalException("EC-FUNCTION-NOT-FOUND", detail);
        }
        return p;
    }

    /// <summary>The address a function-pointer argument sends into the record allocated for its formal parameter: "if the
    /// formal parameter is of class index, object, or pointer, a SET statement" (§2023:14.2.3 GR9; GR10 says it of BY VALUE), so
    /// §2023:14.9.39.4 GR14 holds. An address that is neither NULL nor of a matching function
    /// (<see cref="FunctionSignatureMatches"/>) sets the fatal EC-FUNCTION-PTR-INVALID where its checking is enabled
    /// (<paramref name="check"/>, the statement's compile-time TURN state), before anything is activated. Unchecked, the SET changes nothing and
    /// the record keeps the NULL it was allocated with.</summary>
    /// <param name="p">The argument's content.</param>
    /// <param name="signature">The signature of the prototype the formal is described with, or null for none.</param>
    /// <param name="check">Whether checking for EC-FUNCTION-PTR-INVALID is on at the statement.</param>
    [GeneratedCodeCallable]
    public FunctionPointer SentFunctionPointer(FunctionPointer p, string? signature, bool check)
    {
        if (FunctionSignatureMatches(p, signature)) return p;
        return check ? throw InvalidFunctionPointer() : FunctionPointer.Null;
    }

    /// <summary>§2023:14.9.39.4 GR14's fatal EC-FUNCTION-PTR-INVALID, set to exist: the one raise of it, thrown by a SET whose checking is
    /// enabled for the statement's guard to select a declarative.</summary>
    [GeneratedCodeCallable]
    public CobolFatalException InvalidFunctionPointer()
    {
        _exceptions.Set("EC-FUNCTION-PTR-INVALID", fatal: true);
        return new CobolFatalException("EC-FUNCTION-PTR-INVALID",
            "the address a SET sends is neither NULL nor the address of a function with the signature of its prototype (ISO §2023:14.9.39.4 GR14)");
    }
}
