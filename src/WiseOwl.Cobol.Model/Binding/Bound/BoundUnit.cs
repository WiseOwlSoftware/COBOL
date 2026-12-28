// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>One program unit of the compilation group: its identity, containment, PROGRAM-ID attributes
/// (ISO §2023:11.10 / §2023:8.6.6), bound model, and the GLOBAL bridges its class must emit (§2023:13.18.27.4 GR2).
/// <para>The binder owns the bound model; the emitter consumes it read-only through <see cref="BoundCompilation"/>.</para></summary>
internal sealed class BoundUnit
{
    /// <summary>program-name-1 / user-function-name-1 in the lexer's edition spelling: the declared COBOL name. This is what a
    /// reference by a user-defined word resolves against (§2023:10.7.3 SR2's END PROGRAM match, §2023:14.9.4.3 SR15's
    /// AS NESTED literal, <c>FUNCTION user-function-name</c>) and what FUNCTION MODULE-NAME reports
    /// (docs/conformance DOC-A.1-135, the §2023:15.65.4 RV4 determination). Never the AS literal. A word holding a character
    /// the edition does not fold carries a stand-in here (<c>CobolNames.EditionSpelling</c>); a listing or a diagnostic
    /// prints <see cref="WrittenName"/>.</summary>
    public required string Name;
    /// <summary><see cref="Name"/> As the programmer wrote it (<c>CobolWordRule.WrittenSpelling</c> of the program-name token):
    /// the spelling the symbol table's program entry, and every diagnostic that names the unit, print. Equal to
    /// <see cref="Name"/> for a word of basic characters.</summary>
    public required string WrittenName;
    /// <summary>The name externalized to the operating environment: the <c>AS</c> phrase's literal-1 when the
    /// identification division specifies one, else <see cref="Name"/> (ISO §2023:11.10.4 GR1 "Literal-1, if
    /// specified, is the name of the program that is externalized to the operating environment"; §2023:11.5.4 GR1/GR2
    /// for a function; §2023:8.3.2.2 makes the two distinct: with an AS phrase, "the content of the literal specified in that AS
    /// phrase is a name that is externalized to the operating environment"). This is what a reference by a
    /// literal resolves against, and §2023:8.3.2.2 makes that exhaustive: "Externalized names shall be referenced
    /// in a source element only: 1) in the AS phrase in a repository paragraph entry, 2) in the AS phrase in
    /// an EXTERNAL clause, 3) as program-name in a CALL statement, 4) as program-name in a CANCEL statement,
    /// 5) as program-name in a program-address-identifier, 6) as method-name in an INVOKE statement or inline
    /// method invocation.  All other references to names for which externalization is permitted shall be
    /// specified using the user-defined words, as opposed to the externalized names." It is also the key of
    /// §2023:12.3.8.4 GR10a's program-definition search.</summary>
    public required string ExternalizedName;
    /// <summary>The name of the unit's class, which no other class of the module has. A contained program's class is a class of the module beside its container's: nested in it, the class of a program
    /// d levels deep would have a name of d parts, and the C# compiler looks a name up, and asks whether it may be used, through every class round it.</summary>
    public required string ClassName;

    /// <summary>Where this unit's source text starts in the compilation group, the character offset of its first
    /// token, a total order over every source element of the group (§2023:12.3.8.4 GR10a / GR11 a): "a program
    /// definition specified PREVIOUSLY in the same compilation group" means a definition whose position is less
    /// than the referencing element's). A contained program's own context carries no start token,
    /// so this reads the first token under it.</summary>
    public required int SourcePosition;
    /// <summary>The resultant position of the unit's first token, which the finished symbol table carries.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor DeclaredAt;
    public BoundUnit? Parent;
    public List<BoundUnit> Children = [];
    public bool Initial, Common, Recursive;
    /// <summary>True for a FUNCTION-ID unit (ISO §2023:9.4, a user-defined function; program-shaped except it
    /// RETURNs a value and always possesses the recursive attribute).</summary>
    public bool IsFunction;
    /// <summary>True for a prototype definition, FUNCTION-ID … IS PROTOTYPE or PROGRAM-ID … IS PROTOTYPE
    /// (ISO §2023:11.10.2 Format 2), a signature-only unit (§2023:10.6.2 SR4: LINKAGE-only data + a
    /// header-only procedure division, screened by <c>PrototypeUnitRules</c>). A function prototype contributes
    /// its signature to the user-function table, a program prototype to the REPOSITORY program-specifier
    /// resolution (§2023:12.3.8.4 GR10b); neither emits a body nor registers in the run unit: the definition
    /// (in-group, else separately compiled) is the activation target. <see cref="IsFunction"/> says which kind.</summary>
    public bool IsPrototype;
    /// <summary>What the unit's data binding hands a backend (<see cref="DataBindResult"/>), frozen once the group tail has
    /// run (<c>ElementBinders.Freeze</c>). The binding phases read the unit's binders through
    /// <c>BindSession.Binders</c>, never through the bound unit.</summary>
    public DataBindResult Data = null!;
    /// <summary>The Places of this unit's data items, built once binding is done (<c>PlaceTablePass</c>) - what the code
    /// generator reads in place of asking the resolver.</summary>
    public PlaceTable Places = null!;
    public BoundProgram Bound = null!;
    /// <summary>The members of this unit's class that hold the storage the units it contains reach, made when the first of them binds; null when it contains none.</summary>
    public GlobalMembers? GlobalMembers;

    /// <summary>The bridge by which this unit's class reaches the member <paramref name="member"/> of a containing program's global storage, or null when no container has one: the nearest container's
    /// (a name is one member along the chain of containers, <c>CsNameScope.HeldOutside</c>).</summary>
    public CallBridge? BridgeTo(string member)
    {
        int depth = 1;
        for (var container = Parent; container is not null; container = container.Parent, depth++)
            if (container.GlobalMembers?.BridgeFrom(member, depth) is { } bridge) return bridge;
        return null;
    }

    /// <summary>The unit's external-repository record (ISO §2023:8.13), written by the binder at
    /// the end of the bind for every unit the compilation publishes (<see cref="BoundCompilation.EntryUnits"/>) when the
    /// compilation updates the repository (<see cref="BoundCompilation.PublishesSignatures"/>); null otherwise. A backend
    /// transcribes it and never encodes one.</summary>
    public RepositoryRecord? Record;

    /// <summary>The identity of a function's signature (<c>PrototypeSignatures.Identity</c>), which its registration states so that §2023:14.9.39.4 GR14
    /// can ask it of an address known at run time; null for a program. Written at the end of the bind (<c>BackendAnswers</c>).</summary>
    public string? SignatureIdentity;

    /// <summary>The §2023:14.8.2 description of each formal, in <c>Linkage.Formals</c> order, and the §2023:14.8.3 description of the
    /// RETURNING item (<see cref="ReturningDescription"/>), each null for an item with no crossing form: what §2023:14.9.4.4 GR3d
    /// compares at a CALL located by name at run time. Built by the binder's one description builder
    /// (<c>ActivationDescriptions</c>) at the end of the bind (<c>BackendAnswers</c>) for a unit a backend
    /// describes: one that checks EC-PROGRAM-ARG-MISMATCH itself (its registration states them) or publishes a host entry
    /// (<see cref="BoundCompilation.EntryUnits"/>, whose arguments state them). Empty for any other unit.</summary>
    public IReadOnlyList<WiseOwl.Cobol.Runtime.Control.ActivationDescription?> FormalDescriptions = [];
    /// <summary>The RETURNING item's description (see <see cref="FormalDescriptions"/>); null when the unit has none or is not
    /// described.</summary>
    public WiseOwl.Cobol.Runtime.Control.ActivationDescription? ReturningDescription;
    /// <summary>For each formal, the position of the first formal of its description (the same in both directions of §2023:9.3.8.2.3's pair mode, <c>OoConformance.SignatureDifference</c>; its own
    /// position for a BY VALUE one): the host entry gives one variable passed to formals of one description one storage, and refuses it for formals of two.
    /// Written at the end of the bind for an entry unit (<see cref="BoundCompilation.EntryUnits"/>); empty for any other.</summary>
    public IReadOnlyList<int> FirstOfDescription = [];

    /// <summary>What this program, function or prototype unit is, as the repository records it.
    /// The one answer: the unit's record, the module's <c>Units</c> index and every <c>[CobolUnit]</c> read it.</summary>
    public RepositoryUnitKind RepositoryKind => (IsFunction, IsPrototype) switch
    {
        (false, false) => RepositoryUnitKind.Program,
        (true, false) => RepositoryUnitKind.Function,
        (false, true) => RepositoryUnitKind.ProgramPrototype,
        (true, true) => RepositoryUnitKind.FunctionPrototype,
    };

    /// <summary>The run-unit-unique registry key, the program table's containment path id (§2023:8.4.6.3, the scope of
    /// program-names), formed by the run-time table's own two formers: an outermost unit's is rooted at its externalized
    /// name, which alone identifies it in a run unit (§2023:8.3.2.2 GRL2.1 externalizes the "program-names of outermost programs",
    /// and "when two or more source elements identify something with the same externalized name, they refer to the same
    /// instance"), so two outermost programs of different externalized names never share one, and a contained unit's is that root and its program-name, which no other unit of
    /// the outermost program has. A run-time datum, never C# text.</summary>
    public string RegistryKey => field ??= Parent is null
        ? WiseOwl.Cobol.Runtime.Control.ProgramTable.OutermostPath(ExternalizedName)
        : WiseOwl.Cobol.Runtime.Control.ProgramTable.ContainedPath(Outermost.RegistryKey, Name);

    /// <summary>The outermost unit that contains this one, or this one.</summary>
    public BoundUnit Outermost
    {
        get
        {
            var unit = this;
            while (unit.Parent is { } container) unit = container;
            return unit;
        }
    }

    /// <summary>The one "CONTAINING DEFINITION" SET of the two prototype-name scope rules: this unit, then each program that contains
    /// it, nearest first. ISO §2023:8.4.6.6 admits "the user-function-name of the containing function definition" and §2023:8.4.6.8 "the
    /// program-name of a containing program definition" with no REPOSITORY entry. The two are the same sentence over two namespaces,
    /// and in §2023:8.4.6.6 "the containing function definition" can only be the element's own definition (a function
    /// definition contains no other source unit, §2023:10.2 gives nested programs to "a program definition for an
    /// outermost program" alone), so "containing" names the definition the reference is written in and every one
    /// enclosing it, all of them of this unit's own kind. The program registry (<c>RepositoryPrototypeBinder.ResolvePrograms</c>),
    /// the function registry's self entry (<c>RepositoryPrototypeBinder.ResolveFunctions</c>) and the DATA-phase TO-phrase screen
    /// (<c>PrototypeNames.DeclaresPrototypeName</c>) all read this set, so "is this name in scope" has one answer in every phase. A
    /// class forest has no unit and so none: a class is neither definition kind.</summary>
    public IEnumerable<BoundUnit> SelfAndContainers()
    {
        for (var u = this; u is not null; u = u.Parent) yield return u;
    }

    /// <summary>The formal parameters of containing programs that this unit sees as GLOBAL names (ISO §2023:13.18.27.4 GR2),
    /// read off the bridges that reach them. Their member names are Uid-keyed and bridged under the same
    /// names, so a contained program renders them as the container does: a forward of one BY REFERENCE passes on the
    /// incoming carrier, its presence (§2023:8.8.4.8.4 GR1c) and the argument area it occupies (§2023:14.2.3 GR8).</summary>
    public IEnumerable<LinkageFormal> InheritedFormals
    {
        get
        {
            for (var container = Parent; container is not null; container = container.Parent)
                foreach (var formal in container.GlobalMembers?.Formals ?? []) yield return formal;
        }
    }
}

/// <summary>One inherited-GLOBAL bridge a nested class emits: a property aliasing the containing instance's
/// member (ISO §2023:13.18.27.4 GR2, the name is visible in every contained program; the storage stays the
/// container's). Built ONLY by <see cref="GlobalMembers"/> from <c>LinkageBinder.GlobalMembersOf</c>, the one list of the
/// members a reference to a global root can render. <paramref name="Formal"/> is set when the bridged member belongs to a
/// formal parameter of the container, its carrier (<see cref="CallBridgeKind.Carrier"/>, whose cell type the emitter
/// derives from it), its argument area (<see cref="CallBridgeKind.ArgumentArea"/>) or an area formal's data-address
/// pointer (<see cref="CallBridgeKind.Address"/>), so the contained program knows the GLOBAL formals in its scope
/// (<see cref="BoundUnit.InheritedFormals"/>). <paramref name="MemberClrName"/> is the member's CLR name, which
/// the bridge declares under the same name, and <paramref name="Anchor"/> is how the contained program reaches the
/// container's member of that name (<c>StorageTierSlice.AnchorOf</c>): two facts the backend joins. <paramref name="Item"/> is the root the member belongs to: the item a <see cref="CallBridgeKind.Field"/> bridge's
/// field holds, and the Tier-B root whose class (<c>DataItem.Class</c>) says how the container declares a
/// <see cref="CallBridgeKind.Backing"/> or <see cref="CallBridgeKind.Cell"/>; null for the other kinds.</summary>
internal sealed record CallBridge(string MemberClrName, ContainerAnchor Anchor, CallBridgeKind Kind, DataItem? Item,
    LinkageFormal? Formal = null)
{
    /// <summary>The order of the bridges of a class: the nearest container's members first, each container's in the order its global storage declares them.</summary>
    public (int Depth, int Member) Place { get; init; }
}

/// <summary>One member of a program's class that a contained program's class may bridge, before it is anchored in one (<see cref="CallBridge"/>).</summary>
internal readonly record struct GlobalMember(string MemberClrName, CallBridgeKind Kind, DataItem? Item, LinkageFormal? Formal = null);

/// <summary>The members of one program's class that hold the storage the programs it contains reach, by name: one table for all of them, whatever their number, since a bridge differs from one contained
/// program to the next only in how far out its container is. <paramref name="storage"/> is the program's, which says how a member is reached.</summary>
internal sealed class GlobalMembers(StorageTierSlice storage)
{
    private readonly Dictionary<string, (int Place, GlobalMember Member)> _members = new(StringComparer.Ordinal);
    private readonly List<LinkageFormal> _formals = [];

    /// <summary>The program's formal parameters among the members' owners, each once.</summary>
    public IReadOnlyList<LinkageFormal> Formals => _formals;

    /// <summary>Adds <paramref name="members"/>. Two global roots can name one member (the records of a GLOBAL file share a class's backing, a GLOBAL redefiner and its anchor share one field), which is
    /// one bridge: a member declared twice is CS0102.</summary>
    public void Add(IEnumerable<GlobalMember> members)
    {
        foreach (var member in members)
            if (_members.TryAdd(member.MemberClrName, (_members.Count, member)) && member.Formal is { } formal && !_formals.Contains(formal))
                _formals.Add(formal);
    }

    /// <summary>The bridge to the member <paramref name="name"/> of a program <paramref name="depth"/> containment levels further in, or null when no member has the name.</summary>
    public CallBridge? BridgeFrom(string name, int depth) =>
        _members.TryGetValue(name, out var found) ? new(name, storage.AnchorOf(name, depth), found.Member.Kind, found.Member.Item, found.Member.Formal) { Place = (depth, found.Place) } : null;
}

/// <summary>The member shape a <see cref="CallBridge"/> aliases.</summary>
internal enum CallBridgeKind
{
    /// <summary>A global root's own typed field (<c>ref {the element type}</c>).</summary>
    Field,
    /// <summary>A Tier-B class's character area (<c>ref CharacterArea</c>).</summary>
    Backing,
    /// <summary>The <c>StorageCell</c> behind a cell-backed class (EXTERNAL / BASED / ADDRESS-OF-taken): a
    /// get-only alias, since two of the three are computed properties.</summary>
    Cell,
    /// <summary>A BASED class's implicit data-address pointer (<c>ref ManagedPointer</c>, ISO §2023:13.18.5.4 GR2).</summary>
    Address,
    /// <summary>A carrier-resident LINKAGE formal's <c>ManagedPointer&lt;T&gt;</c> carrier (its field IS
    /// <c>carrier.Value</c>).</summary>
    Carrier,
    /// <summary>A carrier-resident BY REFERENCE formal's argument area (<c>ref CellPointer?</c>,
    /// <c>LinkageFormal.ArgumentAreaField</c>): what a contained program's forward of the GLOBAL formal passes on, so an
    /// area formal of the next activation occupies the argument's own storage (ISO §2023:14.2.3 GR8).</summary>
    ArgumentArea,
    /// <summary>An INDEXED BY <c>long</c> field of a global table.</summary>
    Index,
    /// <summary>A GLOBAL formal's omitted-argument presence member (a plain <c>bool</c>, not a ref).</summary>
    Presence,
}
