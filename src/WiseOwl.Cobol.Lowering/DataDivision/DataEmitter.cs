// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>The DATA DIVISION emission facade (P7 Step 9l — was <c>Emit/FieldEmitter.cs</c>, split per
/// DESIGN-codegen-backend §2.5 into <see cref="RecordStructEmitter"/> · <see cref="GroupImageCodec"/> (with its
/// <see cref="BitImageCodec"/>) · <see cref="ImageInitializer"/> · <see cref="GroupValueSlicer"/> · <see cref="ValueInitializer"/> ·
/// <see cref="FieldInitializer"/> over the shared memoized, declaration-only <see cref="PhysicalModel"/>): constructs them in
/// dependency order, each dependency a constructor parameter (the layout carries no field's
/// initializer, so nothing is wired back after construction), and forwards the public surface the per-unit emitters
/// consume.</summary>
internal sealed class DataEmitter
{
    private readonly RecordStructEmitter _structs;
    private readonly ImageInitializer _images;
    private readonly ValueInitializer _values;
    private readonly EmitContext _ctx;

    public DataEmitter(EmitContext ctx)
    {
        _ctx = ctx;
        var phys = new PhysicalModel(ctx);
        PhysicalModel.Observer.Value?.Invoke(phys);
        // In dependency order, every dependency a constructor parameter: the declaration-only layout, the
        // VALUE recipe, the image initializer over it, the group-area slicer, and the field initializer above them all.
        _values = new ValueInitializer(ctx);
        _images = new ImageInitializer(ctx, _values);
        var slicer = new GroupValueSlicer(ctx, _images);
        var fields = new FieldInitializer(phys, _values, _images, slicer);
        var codec = new GroupImageCodec(phys);
        GroupImageCodec.Observer.Value?.Invoke(codec);
        _structs = new RecordStructEmitter(ctx, phys, codec, _images, fields);
    }

    /// <summary>Emit every WORKING-STORAGE / FILE-SECTION type, profile, index field, and root field.</summary>
    public void Emit() => _structs.Emit();

    /// <summary>See <see cref="RecordStructEmitter.RootDecl"/>.</summary>
    public (string Type, string Init) RootDecl(DataItem item)
    {
        var (_, init) = _structs.RootDecl(item);
        return (item.EmitFieldType(), EmitHole.Text(init));
    }

    /// <summary>See <see cref="RecordStructEmitter.MethodRedefinesBackingDecl"/>.</summary>
    public (string Name, string Init)? MethodRedefinesBackingDecl(DataItem root) =>
        _structs.MethodRedefinesBackingDecl(root) is var (name, init) ? (name, EmitHole.Text(init)) : null;

    /// <summary><see cref="RecordStructEmitter.RootDecl"/>: the root field's type and its composed initializer as a node.</summary>
    public (EmitType Type, EmitExpr Init) RootDeclNode(DataItem item) => _structs.RootDecl(item);

    /// <summary><see cref="RecordStructEmitter.MethodRedefinesBackingDecl"/>: the backing's name and its initial image as a node, or null.</summary>
    public (string Name, EmitExpr Init)? MethodRedefinesBackingDeclNode(DataItem root) => _structs.MethodRedefinesBackingDecl(root);

    /// <summary>See <see cref="ImageInitializer.NewCell"/>: an ADDRESS-OF-taken record's cell, declared and re-made per
    /// activation (<c>OoEmitter</c>).</summary>
    public string NewCell(DataItem root, int width) => EmitHole.Text(NewCellNode(root, width));

    /// <summary>The node of <see cref="NewCell"/>: the cell's declaration takes it as its initializer (<c>OoEmitter.PointerBackings</c>, kb/Work PB6974).</summary>
    public EmitExpr NewCellNode(DataItem root, int width) => _images.NewCell(root, width);

    /// <summary>⛔ THE ONE STATEMENT OF WHAT AN AREA FORMAL BRINGS TO ITS AREA DECISION, for the
    /// program ABI and the method ABI alike: its §2023:8.5.1.12 atoms when it is a VARIABLE-LENGTH group
    /// (<c>CobolArgAdapt.Area</c> lays it over its argument's area only when the two have the same storage; "null" for
    /// every other area formal), and the factory of the fresh cell it takes whenever it is NOT laid over an argument's
    /// area — an omitted argument, an argument whose storage is not a cell, BY CONTENT / BY VALUE, and (through
    /// <c>CobolArgAdapt.Unbound</c>) the main-program entry that binds no argument. That cell is
    /// <see cref="UnboundFormalRecord"/>: the description's category-default RECORD image (a fresh area holds every
    /// dynamic-capacity table at its FROM capacity, §2023:8.5.1.9.1, so a reference through it never meets a missing
    /// table). A SPACE-filled cell would be read by an omitted national or
    /// numeric formal as byte pairs and invalid data; the record image is the one composition its own codec
    /// reads.</summary>
    public (string Shape, string Fresh) AreaFormalShape(DataItem formal)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        var (shape, fresh) = AreaFormalShape(b, formal);
        return (EmitHole.Text(shape), EmitHole.Text(fresh));
    }

    /// <summary>The nodes of <see cref="AreaFormalShape(DataItem)"/> (kb/Work PB6902: the program class's main-program entry states the adaptation as a node): the formal's
    /// atoms, or a null <c>GroupAtom[]</c>, and the factory of its fresh cell. The text form above is these nodes' holes, so the choice is made once.</summary>
    public (EmitExpr Shape, EmitExpr Fresh) AreaFormalShape(EmitBuilder b, DataItem formal) =>
        (VarGroupWindow.Applies(formal) && VariableLengthCompatibility.GroupAtoms(formal) is { } atoms
                ? _ctx.Atoms.RefNode(b, atoms) : b.Constant(new ArrayType(RuntimeRefs.Types.GroupAtom), null),
            FreshArea(formal, formal.Class!.Width));

    /// <summary>⛔ THE FACTORY OF A FORMAL'S FRESH CELL (<c>static () =&gt; new StorageCell …</c>): the description's
    /// category-default record image of <paramref name="width"/> positions (<see cref="UnboundFormalRecord"/>) with every
    /// dynamic-capacity table seeded at its FROM capacity (<see cref="CellDynSeeds"/>). The activated program's area
    /// formal takes it whenever no argument's area is laid over (<see cref="AreaFormalShape"/>), and a .NET host entry
    /// builds the area it passes from it, so a table the host's area holds is created, grown and
    /// initialized by the description exactly as the program's own is. <paramref name="firstOrdinal"/> is
    /// <see cref="CellDynSeeds"/>'s. The factory is a node, a static lambda of <c>Func&lt;StorageCell&gt;</c> (kb/Work PB6912 step 3b), so the host entry
    /// class takes it as one; a text caller takes its hole.</summary>
    public EmitExpr FreshArea(DataItem formal, int width, int? firstOrdinal = null) => CellFactory(_images.NewCell(formal, width, useValues: false, firstOrdinal));

    /// <summary><c>static () =&gt; cell</c>: the factory of a fresh cell, a <c>Func&lt;StorageCell&gt;</c> the runtime calls when it needs the cell
    /// (<c>CallAbi</c>'s fresh area, <c>ExternalStore.Cell</c>'s first creation).</summary>
    private static Lambda CellFactory(EmitExpr cell)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        return OccurrenceRunEmit.Lambda(b, new GenericInstance(RuntimeRefs.Types.Func_1, [RuntimeRefs.Types.StorageCell]), [], cell);
    }

    /// <summary>⛔ THE UNBOUND VALUE OF A LINKAGE FORMAL (docs/CONFORMANCE.md DOC-A.1-116): what a formal
    /// refers to when no activation bound an argument to it — the main-program entry <c>ICobolProgram.Activate</c>, or
    /// an omitted argument's storage. ISO §2023:13.7.4 GR3 and GR5 leave the access and the initial value to the implementor
    /// when a non-COBOL element activates the program, and §2023:13.18.63.4 GR3 lets a linkage VALUE take effect only during
    /// INITIALIZE, so it is the CATEGORY-DEFAULT value with no VALUE applied: spaces for a character item, the zero
    /// encoding for a numeric item of every usage, length zero for a dynamic-length item, a group's composed from its
    /// elementary items'. ⛔ ITS SHAPE FOLLOWS THE STORAGE, NEVER THE ITEM'S KIND: a CARRIER-resident elementary formal
    /// (<see cref="UnboundFormalCarrier"/>) holds its own field string — one UTF-16 character per national position —
    /// while every RECORD-shaped storage (a group carrier, and any AREA formal's cell, an addressed, REDEFINED or
    /// floating-point elementary one included) holds the record image (<see cref="ImageInitializer.AreaImage"/>, where a national
    /// position is two byte characters). Choosing by <c>IsElementary</c> gave an addressed <c>PIC N(2)</c> area a
    /// 2-character image in a 4-position cell, and its first reference died with EC-BOUND-PTR.</summary>
    public string UnboundFormalRecord(DataItem formal, int width) => EmitHole.Text(_images.AreaImage(formal, width, useValues: false));

    /// <summary>The unbound value of a CARRIER-resident formal's <c>ManagedPointer&lt;string&gt;</c> (see
    /// <see cref="UnboundFormalRecord"/>): an elementary carrier holds the item's own field string with no VALUE applied, which
    /// is the linkage item's category baseline (<see cref="ValueInitializer.InitializerFrom"/>); a group carrier holds
    /// its record image.</summary>
    public string UnboundFormalCarrier(DataItem formal, int width) => EmitHole.Text(UnboundFormalCarrierNode(formal, width));

    /// <summary>The node of <see cref="UnboundFormalCarrier"/> (kb/Work PB6902: the program class declares the carrier field as a node): the item's own field string with
    /// no VALUE applied for an elementary carrier, the record image (<see cref="UnboundFormalRecord"/>'s) for a group carrier.</summary>
    public EmitExpr UnboundFormalCarrierNode(DataItem formal, int width) =>
        formal.IsElementary ? _values.InitializerFrom(formal, effRaw: null) : _images.AreaImage(formal, width, useValues: false);

    /// <summary>See <see cref="ValueInitializer.InitializerFrom"/> — the §2023:13.18.63 VALUE recipe over an operand
    /// the caller supplies (the report section's format-4 lane).</summary>
    public string ValueImageOf(DataItem item, string raw) => EmitHole.Text(ValueOf(item, raw));

    /// <summary><see cref="ValueImageOf"/> as the node a converted family stores (SET condition-name TO TRUE or FALSE, kb/Work PB6874).</summary>
    public EmitExpr ValueOf(DataItem item, string raw) => _values.InitializerFrom(item, raw);

    /// <summary>The SEED image of one EXTERNAL record's run-unit cell — the expression handed to
    /// <c>ExternalStore.Cell(name, seed)</c>. ⛔ THE ONE COMPOSER, because there are TWO call sites that must
    /// agree: the backing property (<c>OoEmitter.ExternalBackings</c>) and the ADDRESS-OF cell reference
    /// (<c>PtrEmitter</c>). Whichever runs first CREATES the cell, so a divergence between them would make the
    /// record's initial content depend on statement order. A plain external item seeds with the category
    /// DEFAULT image (§2023:13.18.63.4 GR4a — its VALUE takes effect only during INITIALIZE); a CONSTANT RECORD seeds
    /// with its §2023:13.18.15.4 GR1 INITIALIZE-composed image (§2023:11.9.10.4 GR7, the one external item initialized at
    /// initial state; the recipe is chosen at the root by <see cref="ValueInitializer.RecipeFor"/>).
    /// <para>The seed is the record's image (<see cref="ImageInitializer.AreaImage"/>), or, when the record has a dynamic-length
    /// half to seed (only a CONSTANT RECORD's VALUE does, §2023:13.18.63.4 GR4a), the factory of the fresh
    /// cell holding both (<see cref="ImageInitializer.NewCell"/>) — seeded ONCE, when the run unit creates the cell.</para></summary>
    public EmitExpr ExternalCellSeed(CallExternalBacking ext)
    {
        bool values = ext.Record.IsConstantRecord;
        return _images.HasCellDynSeeds(ext.Record, values)
            ? CellFactory(_images.NewCell(ext.Record, ext.Width, values))
            : _images.AreaImage(ext.Record, ext.Width, values);
    }
}
