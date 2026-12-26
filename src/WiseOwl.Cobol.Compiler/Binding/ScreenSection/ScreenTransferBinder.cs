// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.ScreenSection;

using Core = CobolParserCore;

/// <summary>
/// The procedure phase of the SCREEN SECTION (docs/rearchitecture/DESIGN-screen-facility.md section 3.1): the operands that are data
/// references, and each elementary item's two transfers. A screen item is a description and not storage, so each item gets a
/// conceptual item, a compiler temporary of its own description, and the transfers are the statements the standard names: the MOVE
/// into the item (§2023:14.9.11.4 GR13, §2023:14.9.1.4 GR13) and, out of it, COMPUTE of NUMVAL or NUMVAL-C over the field's characters
/// or the MOVE (§2023:14.9.1.4 GR22). Every MOVE is bound by <see cref="MoveBinder.BindMoveOf"/>, so editing, justification,
/// de-editing, national conversion and the legality table arrive with no rule written here. An item in a table is bound once,
/// against one occurrence-number temporary per dimension, which subscripts the operand (§2023:13.18.38.4 GR5).
/// </summary>
internal sealed class ScreenTransferBinder(BinderContext ctx, StatementBindContext host)
{
    private EditionContext Edition => ctx.Edition;

    private string Rule(string y2002, string y2014, string y2023) => Edition.Edition.CiteRuleFrom2002(y2002, y2023, y2014);

    /// <summary>Bind the operands and transfers of every screen record this element declares.</summary>
    public void BindScreenRecords()
    {
        foreach (var entry in ctx.Data.State.ScreenEntries.All)
        {
            using var at = Edition.At(entry.Syntax);
            string where = $"screen description entry '{entry.Model.Name ?? "FILLER"}'";
            foreach (var (reference, clause) in entry.Operands)
                entry.Model.Record.Operands.Add(PositionOrColorOperand(reference, clause, where));
            if (entry.Picture is not null) BindTransfers(entry, where);
        }
    }

    /// <summary>The identifier of a LINE or COLUMN clause (§2023:13.18.35.3 SR12, §2023:13.18.14.3 SR12: an elementary unsigned
    /// integer data item) or of a color clause (§2023:13.18.23.3 SR1, §2023:13.18.4.3 SR1: an unsigned integer data item).</summary>
    private BoundOperand PositionOrColorOperand(Core.DataReferenceContext reference, ParserRuleContext clause, string where)
    {
        using var at = Edition.At(reference);
        bool position = clause is Core.ScreenLineClauseContext or Core.ScreenColumnClauseContext;
        // A screen-name is no data item of the four sections. The clause's own rule reports it, so the reference is not resolved
        // as a data reference, which would report the same fact a second time.
        bool screenName = NamesScreenItem(reference);
        BoundOperand? operand = null;
        List<BoundStatement>? steps = null;
        if (!screenName) (operand, steps) = host.Window.Capture(() => host.Operand.FieldOperand(reference));
        var item = (operand as BoundFieldOperand)?.Place.DescribedItem;
        bool integer = item is not null && InOneOfTheFourSections(((BoundFieldOperand)operand!).Place.Item)
            && item.Pic is { Category: PicCategory.Numeric, Scale: 0, Signed: false, IsRecovery: false } && steps is not { Count: > 0 };
        if (screenName || operand is BoundFieldOperand && !integer || operand is not (BoundFieldOperand or BoundOperandError or null))
        {
            string name = clause switch
            {
                Core.ScreenLineClauseContext => "LINE", Core.ScreenColumnClauseContext => "COLUMN",
                Core.ScreenForegroundColorClauseContext => "FOREGROUND-COLOR", _ => "BACKGROUND-COLOR",
            };
            string rule = clause switch
            {
                Core.ScreenLineClauseContext => Rule("§2002:13.16.33.2 SR12", "§2014:13.18.35.2 SR12", "§2023:13.18.35.3 SR12"),
                Core.ScreenColumnClauseContext => Rule("§2002:13.16.14.2 SR12", "§2014:13.18.14.2 SR12", "§2023:13.18.14.3 SR12"),
                Core.ScreenForegroundColorClauseContext => Rule("§2002:13.16.21.2 SR1", "§2014:13.18.23.2 SR1", "§2023:13.18.23.3 SR1"),
                _ => Rule("§2002:13.16.4.2 SR1", "§2014:13.18.4.2 SR1", "§2023:13.18.4.3 SR1"),
            };
            Edition.Error(position ? DiagnosticCatalog.ScreenPositionOperand : DiagnosticCatalog.ScreenColorOperand,
                $"{where}: the identifier '{WrittenSource.Of(reference)}' of the {name} clause shall be described in the file, "
                + "working-storage, local-storage, or linkage section as "
                + $"{(position ? "an elementary unsigned integer data item" : "an unsigned integer data item")}"
                + $"{(screenName ? "; it names a screen item" : "")} ({rule})");
        }
        // The record's operand list keeps one operand for each index the entries hold.
        return operand ?? BoundFailure.Refused<BoundOperandError>(Edition, $"the operand '{WrittenSource.Of(reference)}' of a screen description entry");
    }

    /// <summary>Make the item's conceptual item and bind its transfers.</summary>
    private void BindTransfers(ScreenEntry entry, string where)
    {
        var picture = entry.Picture!;
        string tag = $"R{entry.Model.Record.Ordinal}I{entry.Model.Index}";
        if (Temporary(picture, "__SCR-", "__scr", tag, entry.Justified, entry.BlankWhenZero) is not { } conceptual) return;

        // One occurrence-number temporary per dimension, outermost first.
        List<DataItem> occurrenceItems = [];
        List<Place> occurrences = [];
        for (int d = 0; d < entry.Dimensions.Count; d++)
        {
            var model = new DataItem { Level = 1, CobolName = "__SCR-OCC", ClrName = "__scrOcc", Pic = PicInfo.BinaryItem(Usage.BinaryDouble, signed: true) };
            var temp = ctx.Data.Temps.Create(model, "__SCR-OCC-", "__scrOcc", $"{tag}D{d + 1}");
            if (ctx.Refs.Places.ResolveItem(temp) is not { } place) return;
            occurrenceItems.Add(temp);
            occurrences.Add(place);
        }
        entry.Model.Occurrences = occurrences;

        var numeric = entry.Model.Spec.Category is ScreenFieldCategory.Numeric or ScreenFieldCategory.NumericEdited;
        Place? device = numeric ? DeviceItem(picture, tag) : null;

        // Into the item: FROM, USING or VALUE (§2023:13.18.25.4 GR1, §2023:13.18.61.4 GR1, §2023:13.18.63.4 GR10). An item with
        // none of them has the initial value of §2023:14.9.1.4 GR13 in an ACCEPT: "as if a MOVE statement were executed with the
        // screen item as the receiving field", the sending item ZEROS for a boolean, numeric or numeric-edited item and SPACES for
        // every other category.
        var mark = host.Window.Mark;
        bool written = entry.From is not null || entry.Using is not null || entry.Value is not null;
        BoundOperand? source =
            entry.From is { } from ? from.dataReference() is { } fromReference ? Identifier(entry, fromReference, occurrenceItems, where, "FROM")
                : from.literal() is { } literal ? FromLiteral(host.Literal.LiteralOperand(literal), literal, where) : null
            : entry.Using is { } usingClause ? Identifier(entry, usingClause.dataReference(), occurrenceItems, where, "USING")
            : entry.Value is { } value ? ValueLiteral(value)
            : new BoundFigurative(numeric || entry.Model.Spec.Category is ScreenFieldCategory.Boolean ? 'Z' : 'S');
        if (source is not null and not BoundOperandError)
        {
            if (written && MoveTable16.Validity(source, conceptual, Edition.Edition) is { } refusal)
                Edition.Error(DiagnosticCatalog.ScreenSourceCategory, $"{where}: the operand of the {(entry.Using is not null ? "USING" : entry.From is not null ? "FROM" : "VALUE")} "
                    + $"clause cannot be moved to the screen item: {refusal.Reason} ("
                    + (entry.Using is not null ? Rule("§2002:13.16.59.2 SR2", "§2014:13.18.61.2 SR2", "§2023:13.18.61.3 SR2")
                                               : Rule("§2002:13.16.23.2 SR2", "§2014:13.18.25.2 SR2", "§2023:13.18.25.3 SR2")) + ")");
            else
            {
                List<BoundStatement> steps = [.. host.Window.TakeOperandSteps(mark) ?? []];
                steps.Add(host.Move.BindMoveOf(source, [conceptual], IntoScreenItem));
                // The device form of a numeric item (row I4) is the MOVE of the conceptual item to its device item; a
                // numeric-edited item appears as its own edited characters, and its device item holds the numeric form that
                // stands for a field the operator did not change.
                if (device is not null) steps.Add(host.Move.BindMoveOf(new BoundFieldOperand(conceptual), [device], IntoScreenItem));
                entry.Model.Load = new ScreenLoad(steps, entry.Model.Spec.Category is ScreenFieldCategory.Numeric && device is not null ? device : conceptual)
                {
                    NumericForm = entry.Model.Spec.Category is ScreenFieldCategory.NumericEdited ? device : null,
                };
            }
        }

        // Out of the item: TO or USING (§2023:13.18.56.4 GR1). The identifier of USING was bound above as the source, and one that
        // was refused there is not bound again.
        var destination = entry.To?.dataReference() ?? entry.Using?.dataReference();
        if (destination is null || entry.Using is not null && source is null or BoundOperandError) return;
        mark = host.Window.Mark;
        if (Identifier(entry, destination, occurrenceItems, where, entry.Using is not null ? "USING" : "TO") is not BoundFieldOperand { Place: var receiver }) return;
        if (MoveTable16.Validity(new BoundFieldOperand(conceptual), receiver, Edition.Edition) is { } storeRefusal)
        {
            Edition.Error(DiagnosticCatalog.ScreenDestinationCategory, $"{where}: the screen item cannot be moved to the operand of the "
                + $"{(entry.Using is not null ? "USING" : "TO")} clause: {storeRefusal.Reason} ("
                + (entry.Using is not null ? Rule("§2002:13.16.59.2 SR1", "§2014:13.18.61.2 SR1", "§2023:13.18.61.3 SR1")
                                           : Rule("§2002:13.16.54.2 SR1", "§2014:13.18.56.2 SR1", "§2023:13.18.56.3 SR1")) + ")");
            return;
        }
        List<BoundStatement> store = [.. host.Window.TakeOperandSteps(mark) ?? []];
        if (!numeric)
        {
            // MOVE screen-item TO receiving-field: the field's characters are the conceptual item's own.
            store.Add(host.Move.BindMoveOf(new BoundFieldOperand(conceptual), [receiver], OutOfScreenItem));
            entry.Model.Store = new ScreenStore(conceptual, store);
            return;
        }
        // COMPUTE receiving-field = FUNCTION NUMVAL (text), or NUMVAL-C for a numeric-edited item, over the field's characters: the
        // call a statement of the program would make (NumvalCBinder.NumericValueOf). The text holds the field's characters, or
        // the whole device form for a field the operator did not change, whichever is longer.
        int textLength = Math.Max(entry.Model.Spec.Size, device?.DescribedItem?.Pic?.Length ?? 0);
        var textPicture = new PicInfo(PicCategory.Alphanumeric, Usage.Display, Length: textLength, Digits: 0, Scale: 0, Signed: false);
        if (Temporary(textPicture, "__SCR-TEXT-", "__scrText", tag, justified: false, blankWhenZero: false) is not { } text) return;
        var function = entry.Model.Spec.Category is ScreenFieldCategory.Numeric ? IntrinsicFunction.Numval : IntrinsicFunction.NumvalC;
        if (host.Intrinsic.Calls.NumvalC.NumericValueOf(function, new BoundFieldOperand(text), CurrencyStringOf(picture)) is not BoundIntrinsicCall call) return;
        // The receiving field of a COMPUTE is numeric or numeric-edited (§2023:14.9.8.3 SR1), and the clause admits every operand
        // the screen item can be moved to (§2023:13.18.56.3 SR1). For an operand COMPUTE does not take, the value NUMVAL returns is
        // stored in the screen item and the screen item is moved to the operand, the MOVE the syntax rule measures.
        bool resultant = ArithmeticReceiverBinder.IsResultant(receiver, editedOk: true);
        BoundStatement? thenMove = resultant ? null : host.Move.BindMoveOf(new BoundFieldOperand(conceptual), [receiver], OutOfScreenItem);
        BoundCompute Compute(SizeErrorPhrase? sizeError) => new(call, [host.Resultant.ReceiverOf(resultant ? receiver : conceptual, rounded: null)], sizeError);
        var operandSteps = store.ToArray();
        store.Add(Compute(sizeError: null));
        if (thenMove is not null) store.Add(thenMove);
        entry.Model.Store = new ScreenStore(text, store) { Checked = SizeChecked(operandSteps, Compute, thenMove, tag) };
    }

    /// <summary>The currency string NUMVAL-C looks for in the characters of a numeric-edited screen item (§2023:14.9.1.4 GR22 b): the
    /// one its own PICTURE's currency symbol stands for (§2023:12.3.7.4 GR13), which is the string the item shows. General rule 22
    /// writes the function without argument-2, where the function looks for the one currency string of the compilation unit
    /// (§2023:15.68.3 AR3, AR4 a), so an item whose PICTURE has no currency symbol admits that string, and none in a compilation unit
    /// that has several (docs/rearchitecture/DESIGN-screen-facility.md row U14).</summary>
    private string CurrencyStringOf(PicInfo picture) =>
        picture.CurrencyClass is null ? ctx.Data.State.Configuration.SoleCurrencyString ?? "" : picture.CurrencyString ?? "$";

    /// <summary>The COMPUTE of a numeric transfer as an ACCEPT with EC-SIZE-TRUNCATION checking runs it. General rule 22 writes the
    /// COMPUTE without a SIZE ERROR phrase, so a value "further from zero than permitted for the associated resultant data item"
    /// sets EC-SIZE-TRUNCATION to exist under checking (§2023:14.7.5) and the receiving item is unchanged. The transfer runs
    /// outside the statement, which raises the condition once the CRT status and the cursor locator are stored (row U13 of the
    /// design), so here the COMPUTE takes the size error itself and records it in a temporary; the MOVE to an operand that
    /// COMPUTE does not take follows only a COMPUTE without one.</summary>
    private ScreenSizeChecked? SizeChecked(IReadOnlyList<BoundStatement> operandSteps, Func<SizeErrorPhrase?, BoundCompute> compute, BoundStatement? thenMove, string tag)
    {
        if (Temporary(PicInfo.BinaryItem(Usage.BinaryDouble, signed: true), "__SCR-SIZE-", "__scrSize", tag, justified: false, blankWhenZero: false) is not { } sizeError)
            return null;
        BoundStatement Set(string value) => host.Move.BindMoveOf(host.Literal.NumericLiteralOperand(value), [sizeError], OutOfScreenItem);
        return new ScreenSizeChecked(
            [Set("0"), .. operandSteps, compute(new SizeErrorPhrase([Set("1")], thenMove is null ? null : [thenMove]))], sizeError);
    }

    /// <summary>The MOVE into a screen item.</summary>
    private static readonly ImplicitMovePhrase IntoScreenItem = new("DISPLAY screen", "ISO §2023:14.9.11.4 GR13")
    {
        Cite2002 = "ISO §2002:14.8.10.3 GR12", Cite2014 = "ISO §2014:14.9.10.3 GR13", ValidityAskedByStatement = true,
    };

    /// <summary>The MOVE out of a screen item.</summary>
    private static readonly ImplicitMovePhrase OutOfScreenItem = new("ACCEPT screen", "ISO §2023:14.9.1.4 GR22")
    {
        Cite2002 = "ISO §2002:14.8.1.3 GR22", Cite2014 = "ISO §2014:14.9.1.3 GR22", ValidityAskedByStatement = true,
    };

    /// <summary>A compiler temporary of a description.</summary>
    private Place? Temporary(PicInfo picture, string cobolPrefix, string clrPrefix, string tag, bool justified, bool blankWhenZero)
    {
        var model = new DataItem { Level = 1, CobolName = cobolPrefix + "MODEL", ClrName = clrPrefix + "Model", Pic = picture, Justified = justified, BlankWhenZero = blankWhenZero };
        return ctx.Refs.Places.ResolveItem(ctx.Data.Temps.Create(model, cobolPrefix, clrPrefix, tag));
    }

    /// <summary>The device item of a numeric or numeric-edited item (docs/rearchitecture/DESIGN-screen-facility.md row I4): the
    /// numeric-edited item <c>-9(i).9(d)</c> with the program's decimal separator, no sign position for an item that holds no sign and no
    /// point without decimal places. Null when the PICTURE has no digit position.</summary>
    private Place? DeviceItem(PicInfo picture, string tag)
    {
        // The digit positions each side of the point and the sign are the item's own answers (PicInfo.WidestReceiving, HoldsSign):
        // an edited PICTURE keeps them in its mask.
        var (scale, integerDigits) = PicInfo.WidestReceiving([picture]);
        int integers = Math.Max(integerDigits, 0), decimals = Math.Max(scale, 0);
        if (integers + decimals == 0) return null;
        bool comma = ctx.Data.State.Configuration.DecimalPointIsComma;
        string text = (picture.HoldsSign ? "-" : "")
            + (integers > 0 ? $"9({integers})" : "") + (decimals > 0 ? $"{(comma ? ',' : '.')}9({decimals})" : "");
        var device = PictureAnalyzer.Analyze(text, picture.Usage == Usage.National ? Usage.National : Usage.Display, Edition, "the device item of a screen item",
            currencies: ctx.Data.State.Configuration.CurrencySigns, decimalPointIsComma: comma);
        return device.IsRecovery ? null : Temporary(device, "__SCR-DEV-", "__scrDev", tag, justified: false, blankWhenZero: false);
    }

    /// <summary>A literal of the FROM clause; §2023:13.18.25.3 SR5 (from 2014) refuses a zero-length one.</summary>
    /// <summary>The literal of the VALUE clause: the one written, or the one a constant-name stands for (§2023:13.10.3 SR2,
    /// §2023:13.10.4 GR1).</summary>
    private BoundOperand? ValueLiteral(Core.ValueClauseOperandContext value) =>
        value.nonNumericLiteral() is { } quoted ? host.Literal.NonNumericLiteralOperand(quoted)
        : ctx.Data.ScreenValueWord(value) is { } word && host.Literal.LiteralAliasOf(word) is { } alias ? host.Literal.AliasOperand(alias)
        : host.Literal.NumericLiteralOperand(value.GetText());

    /// <summary>The literal-1 of the FROM clause, written or named by a constant-name: from 2014 it is no zero-length literal
    /// (§2023:13.18.25.3 SR5).</summary>
    private BoundOperand? FromLiteral(BoundOperand operand, ParserRuleContext literal, string where)
    {
        if (Edition.Edition.ScreenOperandRulesOf2014 && OperandWidth.KnownWidth(operand) == 0)
        {
            using var at = Edition.At(literal);
            Edition.Error(DiagnosticCatalog.ScreenFromZeroLength, $"{where}: the FROM clause writes a zero-length literal ("
                + Edition.Edition.CiteRuleFrom2014("§2014:13.18.25.2 SR5", "§2023:13.18.25.3 SR5") + ")");
            return null;
        }
        return operand;
    }

    /// <summary>The identifier of FROM, TO or USING. For an item in a table it is written without subscripts and is an element of
    /// a table of the same dimensions (§2023:13.18.38.3 SR13, §2023:13.18.25.3 SR3), and it is bound subscripted by the
    /// occurrence-number temporaries.</summary>
    private BoundOperand? Identifier(ScreenEntry entry, Core.DataReferenceContext reference, List<DataItem> occurrenceItems, string where, string clause)
    {
        using var at = Edition.At(reference);
        if (NamesScreenItem(reference))
        {
            Edition.Error(DiagnosticCatalog.ScreenOperandItem, $"{where}: the identifier '{WrittenSource.Of(reference)}' of the {clause} "
                + "clause names a screen item; identifier-1 shall be defined in the file, working-storage, local-storage, or linkage "
                + $"section ({SectionRule(clause)})");
            return null;
        }
        if (entry.Dimensions.Count == 0)
        {
            var plain = host.Operand.FieldOperand(reference);
            if (plain is BoundFieldOperand { Place: var operandPlace })
                return OperandItemAdmitted(operandPlace.Item, operandPlace.DescribedItem, reference, where, clause) ? plain : null;
            // A constant-name or a symbolic-character stands where a literal is written (§2023:13.10.4 GR1): it is the literal-1 of
            // the FROM clause. TO and USING have no literal: their operand is a data item of the four sections.
            if (plain is null or BoundOperandError) return plain;
            if (clause == "FROM" && host.Literal.LiteralAliasOf(reference) is not null) return FromLiteral(plain, reference, where);
            Edition.Error(DiagnosticCatalog.ScreenOperandItem, $"{where}: the operand '{WrittenSource.Of(reference)}' of the {clause} "
                + "clause names no data item of those sections; identifier-1 shall be defined in the file, working-storage, "
                + $"local-storage, or linkage section ({SectionRule(clause)})");
            return null;
        }
        string tableRule = Rule("§2002:13.16.36.2 SR12", "§2014:13.18.38.2 SR13", "§2023:13.18.38.3 SR13");
        if (WrittenQualifiedName.Of(reference) is not { } written || ctx.Refs.Names.DataItemNamed(written) is not { } named
            || reference.GetText().Contains('('))
        {
            Edition.Error(DiagnosticCatalog.ScreenOccursOperandTable, $"{where}: the screen item is in a table, so the identifier "
                + $"'{WrittenSource.Of(reference)}' of the {clause} clause shall be a table element written without subscripts ({tableRule})");
            return null;
        }
        List<int?> dimensions = [];
        bool depending = false;
        for (var p = named; p is not null; p = p.Parent)
            if (p.IsTable) { dimensions.Insert(0, p.Occurs); depending |= p.OccursSpec?.Depending is not null || p.Occurs is null; }
        // A dimension of the screen item whose OCCURS clause is refused has no number of occurrences to compare: the operand is held to
        // the number of dimensions and to the others.
        if (depending || dimensions.Count != entry.Dimensions.Count
            || dimensions.Zip(entry.Dimensions).Any(pair => pair.Second is { } ofScreenItem && pair.First != ofScreenItem))
        {
            string ofItem = entry.Dimensions.All(d => d is not null) ? $"{string.Join(" by ", entry.Dimensions)} occurrences"
                : entry.Dimensions.Count == 1 ? "one dimension" : $"{entry.Dimensions.Count} dimensions";
            Edition.Error(DiagnosticCatalog.ScreenOccursOperandTable, $"{where}: the screen item is in a table of "
                + $"{ofItem}, and '{WrittenSource.Of(reference)}' of the {clause} clause is "
                + (depending ? "in a table of a variable number of occurrences" : dimensions.Count == 0 ? "in no table" : $"in a table of {string.Join(" by ", dimensions)} occurrences")
                + $"; the two shall have the same number of dimensions and of occurrences in each ({tableRule})");
            return null;
        }
        if (!OperandItemAdmitted(named, named, reference, where, clause)) return null;
        List<Position> subscripts = [];
        foreach (var occurrence in occurrenceItems)
        {
            if (PlaceBuilder.BuildAccessPath(occurrence, []) is not { } path) return null;
            subscripts.Add(new PositionItemRead(path, occurrence, PositionReadForm.Subscript));
        }
        return ctx.Refs.ResolveByName(written, subscripts) is { } place ? new BoundFieldOperand(place) : null;
    }

    /// <summary>Whether the reference names a screen item and no data item.</summary>
    private bool NamesScreenItem(Core.DataReferenceContext reference) =>
        WrittenQualifiedName.Of(reference) is { } written && ctx.Refs.Names.DataItemNamed(written) is null
        && ScreenNames.Resolve(ctx.Data.State.Screens, written.Name, written.QualifierWords).Count > 0;

    /// <summary>"in the file, working-storage, local-storage, or linkage section": the sections of the identifier of FROM, TO,
    /// USING, LINE, COLUMN and the color clauses.</summary>
    private static bool InOneOfTheFourSections(DataItem item) =>
        item.Section is EntrySection.File or EntrySection.WorkingStorage or EntrySection.LocalStorage or EntrySection.Linkage;

    /// <summary>The rule that names the sections of identifier-1: §2023:13.18.25.3 SR1 (FROM), §2023:13.18.56.3 SR2 (TO),
    /// §2023:13.18.61.3 SR3 (USING).</summary>
    private string SectionRule(string clause) =>
        clause == "FROM" ? Rule("§2002:13.16.23.2 SR1", "§2014:13.18.25.2 SR1", "§2023:13.18.25.3 SR1")
        : clause == "TO" ? Rule("§2002:13.16.54.2 SR2", "§2014:13.18.56.2 SR2", "§2023:13.18.56.3 SR2")
        : Rule("§2002:13.16.59.2 SR3", "§2014:13.18.61.2 SR3", "§2023:13.18.61.3 SR3");

    /// <summary>The rules of the item a FROM, TO or USING clause names: it is defined in one of the four sections, and from 2014 it
    /// is no variable-length group (§2023:13.18.25.3 SR4, §2023:13.18.56.3 SR2, §2023:13.18.61.3 SR3). False after the report, so
    /// that no rule of the transfer is asked of a refused operand. <paramref name="item"/> is the item the identifier names,
    /// <paramref name="described"/> the item whose description the reference has (null for a reference-modified one).</summary>
    private bool OperandItemAdmitted(DataItem item, DataItem? described, Core.DataReferenceContext reference, string where, string clause)
    {
        if (!InOneOfTheFourSections(item))
        {
            Edition.Error(DiagnosticCatalog.ScreenOperandItem, $"{where}: the identifier '{WrittenSource.Of(reference)}' of the {clause} "
                + $"clause shall be defined in the file, working-storage, local-storage, or linkage section ({SectionRule(clause)})");
            return false;
        }
        if (!Edition.Edition.ScreenOperandRulesOf2014 || described is not { IsGroup: true } || !RecordTree.HasVariableLengthSubordinate(described)) return true;
        Edition.Error(DiagnosticCatalog.ScreenOperandItem, $"{where}: the identifier '{WrittenSource.Of(reference)}' of the {clause} "
            + "clause is a variable-length group ("
            + (clause == "FROM" ? Edition.Edition.CiteRuleFrom2014("§2014:13.18.25.2 SR4", "§2023:13.18.25.3 SR4")
               : clause == "TO" ? Edition.Edition.CiteRuleFrom2014("§2014:13.18.56.2 SR2", "§2023:13.18.56.3 SR2")
               : Edition.Edition.CiteRuleFrom2014("§2014:13.18.61.2 SR3", "§2023:13.18.61.3 SR3")) + ")");
        return false;
    }
}
