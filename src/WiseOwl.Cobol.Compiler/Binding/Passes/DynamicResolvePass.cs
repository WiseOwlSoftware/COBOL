// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The DynamicResolve pass: row 18 of the per-unit resolve pipeline (StrongTypeChecked to CapacityRegistersMinted). It runs before OdoResolve,
/// whose data-name-1 may be a CAPACITY register (§2023:13.18.38.4 GR15, a numeric data item).
/// </summary>
internal sealed class DynamicResolvePass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "DynamicResolve";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.StrongTypeChecked;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.CapacityRegistersMinted;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.OccursDynamic;

    /// <summary>
    /// Post-build OCCURS DYNAMIC pass (ISO §2023:13.18.38 Format 4 / §2023:8.5.1.9; data-model D9): for each dynamic-capacity
    /// table carrying a <c>CAPACITY IN data-name-3</c> phrase, synthesize the IMPLICITLY-defined CAPACITY register
    /// (SR30) — a VIEW over the table's current capacity, an unsigned integer (SR31) — and index it by name so the
    /// <see cref="ReferenceResolver"/> can build a <see cref="CapacityRegisterPlace"/>. The register is NOT a stored
    /// field (no <c>FieldEmitter</c> entry): its value IS the runtime <c>CobolDynTable&lt;T&gt;.Capacity</c>. A
    /// register-name that duplicates an explicit data-name (or another table's register) violates the
    /// implicit-definition rule → COBOL1523. Placement/declaration guards: SR28 FROM ≤ TO (1522); the FILE
    /// SECTION prohibition §2023:8.5.1.9.1 (1526).
    /// <para>⛔ A FORMAT 1 VALUE ON OR UNDER A DYNAMIC ENTRY IS NOT THIS PASS'S BUSINESS — see the note below the
    /// SR28 guard. It carries no capacity derivation to stage, so there is nothing here to guard.</para>
    /// </summary>
    public void Run(DataBinder binder)
    {
        foreach (var item in binder.Forests.ClauseResolutionForest())
        {
            if (item.OccursSpec is not { IsDynamic: true } spec) continue;
            // The dynamic-capacity OCCURS phrase is COBOL-2014's: below it the edition gate (COBOL0900) refuses the phrase and its
            // rules (§2014:13.18.38.2 SR28, SR30; §2014:8.5.1.6.3 item 3) are the later edition's, so the refusal alone speaks.
            bool rulesApply = ConstructRegistry.IsAvailable(binder.Edition.Edition, Constructs.OccursDynamic2014);
            using var _ = binder.Edition.At(item, DataClauseKind.Occurs);
            string subject = item.DisplayName;

            // §2023:8.5.1.9.1 SR3 (:8195) — a dynamic-capacity table "may be defined in any place, OTHER THAN the file
            // section" (its out-of-line CobolDynTable has no place in a record image). Reject a dynamic table whose
            // storage root is an FD/SD record.
            // ⛔ A fault of PLACEMENT is positioned at the entry that placed it: a table that reaches the
            // record through a TYPE or SAME AS clause is legal in the declaration it is copied from, so the error is
            // at the clause's subject (DataItem.ReferenceSite) — the FD record or the group inside it — never at the
            // working-storage declaration, whose line the user would be told to change.
            // §2023:8.5.1.9.1 SR3: a dynamic-capacity table in a FILE SECTION record (its root is an FD or SD record) is refused.
            if (rulesApply && item.Root.RecordOfFile is not null)
            {
                using var __ = binder.Edition.At(item.ReferenceSite);
                binder.Edition.Error(DiagnosticCatalog.DynamicCapacityTableInFileSection, $"OCCURS DYNAMIC on '{subject}': a dynamic-capacity table shall not be "
                    + "defined in the FILE SECTION (" + binder.Edition.Edition.CiteRuleFrom2014("§2014:8.5.1.6.3 SR3", "§2023:8.5.1.9.1 SR3") + ")" + item.ViaReference);
            }

            // SR28 (:19987): integer-4 (FROM) shall be nonnegative and integer-5 (TO), if both present, shall be
            // GREATER THAN integer-4. (FROM<0 cannot be written — the grammar takes an unsigned integerLiteral.)
            if (rulesApply && spec.InitialCap is { } from && spec.ExpectedMax is { } to && to <= from)
                binder.Edition.Error(DiagnosticCatalog.DynamicCapacityBoundsInvalid, $"OCCURS DYNAMIC FROM {from} TO {to} on '{subject}': the expected "
                    + $"capacity (TO integer-5) shall be greater than the minimum capacity (FROM integer-4) "
                    + "(" + binder.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR28", "§2023:13.18.38.3 SR28") + ")");

            // ⛔ A TYPE DECLARATION DEFINES NO REGISTER: SR28 above is a fact of the written phrase and is
            // asked of the declaration too (§2023:4.3), but the CAPACITY register is "implicitly defined" by an OCCURS entry that
            // IS placed (SR30), and a type declaration has no storage (§2023:13.18.58.4 GR2) — each clone mints its own.
            if (DataForests.InTypeDeclaration(item)) continue;

            // ⛔ NO GUARD BELONGS HERE FOR A **FORMAT 1** VALUE ON OR UNDER A DYNAMIC ENTRY, AND THE RULE THAT
            //    LOOKS LIKE ONE DOES NOT REACH IT (the fixed-capacity lane makes the same two-arm
            //    dispatch).
            //
            //    A COBOL1528 refusal here would cite §2023:13.18.63.4 GR16 ("If an OCCURS clause with the DYNAMIC
            //    phrase is specified in the same entry as the VALUE clause, or in any entry superordinate to it,
            //    the initial capacity of the associated dynamic-capacity table is calculated according to the
            //    following subrules") and reading its subrule (b) ("If no TO phrase is specified in the VALUE
            //    clause, the initial capacity is set equal to the expected capacity specified in the OCCURS
            //    clause") as reaching a Format 1 `VALUE IS literal-1`, which trivially has no TO phrase. IT DOES
            //    NOT. GR16 sits under the **FORMAT 2** general-rule heading (GR11–GR16), and §2023:13.18.63 states
            //    cross-band application EXPLICITLY and in ONE direction only — GR11 "General rules 1, 2, 3, 4, 5,
            //    6, 7, 8, and 10 above apply", GR17, GR21, GR24 all import FORMAT 1 rules INTO another band, and
            //    nothing imports GR12–GR16 into FORMAT 1. The syntax rules settle it independently: §2023:13.18.63.3
            //    SR22 ("A VALUE clause without the TO phrase shall not be specified in the same entry as an OCCURS
            //    clause with a DYNAMIC phrase but no TO phrase, or in any entry subordinate to such an OCCURS
            //    clause") is the rule that keeps GR16b from having no operand, and IT TOO is in the FORMAT 2 band
            //    (SR16–SR23) with no FORMAT 1 counterpart. Were GR16 to reach Format 1, `05 A PIC X OCCURS DYNAMIC
            //    FROM 2 VALUE "Z".` would hit GR16b with no expected capacity to set — a hole the standard would
            //    have had to close and did not, because there is no hole.
            //
            //    So a Format 1 VALUE here is CONFORMING SOURCE with a fully determined meaning, and refusing it
            //    would reject legal COBOL (§2023:13.18.38.3 has no rule forbidding VALUE on a Format 4 entry):
            //      • CAPACITY — §2023:14.6.2.3.2 item 6, "For each dynamic-capacity table, except where the table is
            //        defined by an elementary entry with a VALUE clause, the capacity of the table is set to the
            //        minimum capacity specified in the corresponding OCCURS clause", with §2023:13.18.38.4 GR16
            //        "Integer-4 is the minimum capacity of the table. If integer-4 is absent, a value of zero is
            //        assumed for it." The item-6 EXCEPTION is the carve-out that lets a GR16-derived (Format 2)
            //        capacity survive this step, and it changes NOTHING for a Format 1 VALUE either way: §2023:8.5.1.9.1
            //        gives the same number from the other side — "The current capacity of a dynamic-capacity table
            //        may be initialized explicitly in the FROM phrase of the OCCURS clause or implicitly in the
            //        VALUE clause. If neither is specified, the current capacity is initialized to zero" — and
            //        GR16 is the only "implicitly in the VALUE clause" mechanism there is. FROM (or zero) both ways.
            //      • CONTENT — §2023:13.18.63.4 GR9, "A VALUE clause specified in a data description entry that contains
            //        an OCCURS clause or in an entry that is subordinate to an OCCURS clause causes every occurrence
            //        of the associated data item to be assigned the specified value", reinforced by §2023:13.18.38.4 GR1
            //        (band "FORMATS 1, 2 AND 4" — Format 4 IS the dynamic-capacity table): "Except for the OCCURS
            //        clause itself, all data description clauses associated with an item whose description includes
            //        an OCCURS clause apply to each occurrence of the item described."
            //
            //    Both are already what the emitter does with no code of its own: FieldInitializer.FieldInit opens a
            //    CobolDynTable at `OccursSpec.InitialCap ?? 0` and seeds EVERY occurrence from the one-occurrence
            //    initializer, which for a Format 1 VALUE is DataItem.ValueAt → RawValue. The refusal's two arms
            //    disagreed with each other, too, which is what gave the defect away: the GROUP arm fired only when
            //    the OCCURS carried a TO, so `OCCURS DYNAMIC FROM 3.` with subordinate VALUEs compiled and seeded
            //    correctly while `OCCURS DYNAMIC FROM 3 TO 9.` — the SAME construct, one optional phrase apart —
            //    was refused, and the ELEMENTARY arm ignored the TO entirely and refused both.

            // The register: an unsigned-integer VIEW over the table's Capacity (SR31) — a native-binary PicInfo so
            // the numeric pipeline reads {tablePath}.Capacity (a long) as a scale-0 integer; no stored field. The
            // implementor digit count is 10 (unsigned BinaryLong): the CobolDynTable implementor maximum,
            // 0x3FFF_FFFF ≈ 1.07e9, fits in 10 digits (§2023:8.5.1.9.1 — "a number of digits sufficient to hold the
            // maximum"). Kept off ByName/Roots — reachable ONLY through a register-name map, which only
            // CapacityRegisterNames.CapacityRegisterNamed reads.
            // ⛔ MINTED FOR EVERY DYNAMIC TABLE, NAMED ONLY WHEN `CAPACITY IN data-name-3` IS WRITTEN: the view over the table's current capacity is what FUNCTION LENGTH / BYTE-LENGTH read for a
            // variable-length group (§2023:15.50.4 RV7c / §2023:15.14.4 RV6c — "based on their current capacity"), whether or
            // not the program gave the register a name. An unnamed register has no CobolName and no
            // CapacityRegisters entry, so no COBOL reference can reach it.
            // ⛔ IT CARRIES A REAL POSITION IN THE HIERARCHY: §2023:13.18.38.3 SR30 — "If qualifiers are
            // required for uniqueness, it shall be treated as though implicitly defined at the same level as the
            // entry containing the OCCURS clause" — so its Parent is the OCCURS entry's Parent, making it a SIBLING
            // of the table. That one assignment is what lets the ONE §2023:8.4.2.2 qualifier matcher
            // (QualifierChains.QualifierChainMatches) answer `WS-CAP OF WS-TABLE`, and what makes the register of a table
            // NESTED under another table answer SubscriptArity > 0 — the §2023:8.4.2.3.3 SR3/SR5-vs-§2023:13.18.38.3 SR31 conflict that
            // ReferenceResolver.CapacityRegisterFor reports, instead of the flat name-dictionary's false "not
            // defined". It is NOT added to Parent.Children: the register has no storage and takes no record slot.
            var reg = RegisterOf(item.Parent, item, spec.CapacityName, spec.CapacityNameWritten, binder.TakeUid());
            spec.CapacityRegister = reg;

            if (spec.CapacityName is not { } capName) continue;
            using var atName = binder.Edition.At(spec.CapacityNameAt);

            // SR30 — data-name-3 is implicitly defined at the OCCURS entry, so it must not also be an explicit
            // data-name (a duplicate definition), a constant-name (a reference to it would substitute the literal and never reach the
            // register) nor the CAPACITY register of another dynamic table.
            // ⛔ "ELSEWHERE IN THE SOURCE ELEMENT" IS THIS ELEMENT'S OWN NAMES: a contained
            // program inherits its containers' GLOBAL data-names and CAPACITY registers before this pass runs
            // (InheritContainerGlobalData), and those are defined in ANOTHER source element — this element's own
            // declaration of the spelling hides them (§2023:8.4.6.2.1 GR3) — so only the depth-0 names and registers are the
            // duplicates SR30 forbids (DeclaresOwnDataName; DeclaringDepth).
            // ⛔ "DEFINED ELSEWHERE" COMPARES DEFINITIONS, NOT EXPANSIONS: data-name-3 written once in a
            // type declaration (or under a SAME AS operand) is reproduced by every TYPE / SAME AS copy of its entry,
            // exactly as the table's own data-name is, and SR30's second sentence — "If qualifiers are required for
            // uniqueness, it shall be treated as though implicitly defined at the same level as the entry containing
            // the OCCURS clause" — is how those copies are told apart (`DC OF A`, `DC OF B`). So a register whose
            // table is a copy of the same written entry as every table already listed under the name joins them; only
            // a register of a DIFFERENT written entry, or an explicit data-name, is the duplicate SR30 forbids.
            // ⛔ "THE SOURCE ELEMENT" OF A METHOD'S TABLE IS THE METHOD: a method definition is a source
            // element of its own (§2023:10.5, the census), so its register is judged against ITS data-names
            // and registers only — never against the object's, which §2023:11.7.4 GR5 makes inaccessible to the method when a
            // word is declared in both, and never against a sibling method's. The name lands in the same scope.
            var method = binder.Oo.RootOwner.GetValueOrDefault(item.Root);   // the method whose data the table is, as ScopeOf finds it
            var methodScope = method?.DataScope;
            if (binder.Symbols.DuplicatesCapacityRegister(method, capName, item))
            {
                if (rulesApply)
                    binder.Edition.Error(DiagnosticCatalog.CapacityRegisterNameDuplicated, $"CAPACITY IN '{reg.DisplayName}' on '{subject}': data-name-3 is implicitly "
                        + "defined by the OCCURS DYNAMIC entry and shall not be defined elsewhere in the source element, neither as a data item or constant nor as another "
                        + "CAPACITY register (" + binder.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR30", "§2023:13.18.38.3 SR30") + ")");
                continue;
            }
            // "Defined elsewhere" is any user-defined word of ANOTHER type too (§2023:8.3.2.2: a given user-defined word "may be
            // used as only one type of user-defined word"): the register IS a data-name (SR30 defines it as one), so it
            // is announced through the ONE declaration funnel, which holds it to the
            // one-type-per-word rule against a file-name, an index-name, a condition-name, a section- or paragraph-name
            // declared before OR after it — the procedure-division binder declares those later and its declaration is
            // the one refused.
            // (A method's word lands in the method's own census — the funnel reads it off the declaration scope.)
            if (method is null) binder.Words.DeclareUserWord(capName, UserWordKind.DataName);
            else using (binder.Oo.EnterMethodDeclarations(method)) binder.Words.DeclareUserWord(capName, UserWordKind.DataName);
            binder.Symbols.CapacityRegisters.DeclareCapacityRegister(methodScope, capName, item);
            binder.Demand.RecordRegisterReferences(item);
        }
    }

    /// <summary>The CAPACITY register of <paramref name="table"/> (§2023:13.18.38.4 GR15: "a numeric data item"), an unsigned integer
    /// implicitly defined beside it, under <paramref name="parent"/> (SR30). The one description of a register: the pass mints it once the
    /// data division is bound, and a constant entry's length phrase measures it before (<see cref="DescriptionDemand.CapacityRegisterNamed"/>).
    /// <paramref name="table"/> is null while the table's own entry is still being described.</summary>
    internal static DataItem RegisterOf(DataItem? parent, DataItem? table, string? name, string? written, int uid) => new()
    {
        Level = 49,
        ClrName = NamingConvention.CapacityRegisterName(table?.ClrName ?? DataItem.WordIdentifier(name!)),
        CobolName = name,
        WrittenName = written,
        Pic = PicInfo.BinaryItem(Usage.BinaryLong, signed: false),
        Parent = parent,
        CapacityOf = table,
        Uid = uid,
    };
}
