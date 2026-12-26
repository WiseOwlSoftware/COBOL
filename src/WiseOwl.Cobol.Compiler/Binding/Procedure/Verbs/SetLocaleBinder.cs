// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The SET Formats 11 and 12, the locale (ISO §2023:14.9.39.2; Annex A.4.9 item 9): one binder of the SET format families <see cref="SetBinder"/> dispatches to (DESIGN-architecture-review §8.3).
/// <see cref="SetFormatSelection"/> chose the format before this binder runs.</summary>
internal sealed class SetLocaleBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary><c>SET LOCALE {category… | USER-DEFAULT} TO {identifier-10 | locale-name-1 | USER-DEFAULT | SYSTEM-DEFAULT}</c>
    /// (ISO §2023:14.9.39 Format 11; DESIGN-locale-facility §4.3). The first operand is USER-DEFAULT (GR22 —
    /// the user default is set) or a SET of categories (the printed brace carries choice indicators — §2023:5.2.6.4: one or
    /// more, each at most once, any order; a duplicate is COBOL1666). The TO operand is one dataReference split here:
    /// USER-DEFAULT / SYSTEM-DEFAULT (GR23b/c; SR25 — not with a USER-DEFAULT first operand → COBOL1667), a
    /// locale-name of the SPECIAL-NAMES LOCALE clause (SR26 — undeclared → COBOL1664), else identifier-10, which
    /// shall be an elementary data item of category data-pointer (SR27 → COBOL1668).</summary>
    internal BoundStatement BindSetLocale(Core.SetLocaleStatementContext sl)
    {
        var words = sl.formatWord();                // [0] = LOCALE, [1..] = categories | USER-DEFAULT (formatWords)
        bool setsUserDefault = false;
        var categories = LocaleCategorySet.None;
        // >>COBOL-WORDS (ISO §2023:7.3.10.4 GR2/GR3/GR4): USER-DEFAULT and the LC_ categories are
        // §2023:8.9/§2023:8.10 words the lexer does not tokenize, so the map reaches them only here.
        if (ctx.CobolWords.Is(words[1].GetText(), "USER-DEFAULT"))
        {
            setsUserDefault = true;
            if (words.Length > 2)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticArms.SetLocaleCategories.UserDefaultFirstOperandStandsAlone,
                    WrittenSource.Of(words[2]));
            }
        }
        else
        {
            for (int i = 1; i < words.Length; i++)
            {
                // The CANONICAL word decides the category (GR2/GR4); a de-reserved word resolves to null and
                // is not a category at all (GR3) - the diagnostic below then names it, as it should. A category
                // is a keyword: a word written with an extended letter is none.
                using var atCategory = ctx.Edition.At(words[i]);
                string w = ctx.CobolWords.Resolve(words[i].GetText()) ?? "";
                LocaleCategorySet cat = w switch
                {
                    "LC_ALL" => LocaleCategorySet.All,
                    "LC_COLLATE" => LocaleCategorySet.Collate,
                    "LC_CTYPE" => LocaleCategorySet.Ctype,
                    "LC_MESSAGES" => LocaleCategorySet.Messages,
                    "LC_MONETARY" => LocaleCategorySet.Monetary,
                    "LC_NUMERIC" => LocaleCategorySet.Numeric,
                    "LC_TIME" => LocaleCategorySet.Time,
                    _ => LocaleCategorySet.None,
                };
                if (cat == LocaleCategorySet.None)
                {
                    return BoundRejected.Report(ctx.Edition, DiagnosticArms.SetLocaleCategories.NotLocaleCategoryFirstOperandOne,
                        WrittenSource.Of(words[i]), WrittenSource.Of(words[i]));
                }
                // §2023:5.2.6.4 — "any single alternative shall be specified only once": the SAME word twice is the violation
                // (LC_ALL beside LC_TIME is two different alternatives — redundant, legal).
                bool duplicate = false;
                for (int j = 1; j < i; j++) if (ctx.CobolWords.Is(words[j].GetText(), w)) duplicate = true;
                if (duplicate)
                {
                    return BoundRejected.Report(ctx.Edition, DiagnosticArms.SetLocaleCategories.CategorySpecifiedMoreThanOnceEach,
                        string.Join(' ', words.Skip(1).Take(i).Select(x => x.GetText())), w);
                }
                categories |= cat;
            }
        }
        // The TO operand: USER-DEFAULT / SYSTEM-DEFAULT / locale-name-1 / identifier-10.
        // The grammar split the keywords from the names (setLocaleSource): USER-DEFAULT / SYSTEM-DEFAULT
        // arrive as a formatWord, identifier-10 / locale-name-1 as the sendingIdentifier.
        var source = sl.setLocaleSource();
        string first = setsUserDefault ? "SET LOCALE USER-DEFAULT" : $"SET LOCALE {string.Join(' ', words.Skip(1).Select(x => x.GetText()))}";
        if (source.formatWord() is { } keyword)
        {
            string kw = keyword.GetText();
            bool user = ctx.CobolWords.Is(kw, "USER-DEFAULT");
            if (setsUserDefault)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticArms.SetLocaleUserDefaultSource.IfUserDefaultSpecifiedFirstOperand,
                    first, kw.ToUpperInvariant());
            }
            return new BoundSetLocale(categories, false, user ? LocaleSetSource.UserDefault : LocaleSetSource.SystemDefault, null, null);
        }
        BoundStatement NotADataPointer(string written, string what) =>
            BoundRejected.Report(ctx.Edition, DiagnosticArms.SetLocalePointerCategory.Identifier10ReferenceElementaryDataItem, first,
            written, what);
        string CategoryOf(DataItem item) => item.Pic is { } pic ? $"of category {ItemCategory.CategoryName(pic)}" : "a group";
        var identifier = source.sendingIdentifier();
        string toTextWritten = WrittenSource.Of(identifier);
        var to = identifier.dataReference();
        // A bare word that is a declared locale-name (SR26): §2023:8.3.2.2 keeps the two name types apart within one
        // source element. A locale-name a CONTAINING element declares yields to the referring element's own item of
        // the same spelling — "a source element's reference to such a name, even when it is a different type of
        // user-defined word, is to the item which that source element describes" (§2023:8.4.6.1) — so
        // the own-item test is asked first, and only the locale-name reading records the §2023:8.3.2.2 use.
        if (to is { ChildCount: 1 } && ctx.Symbols.DeclaresConfigurationName(NameClasses.Locale, to.GetText()) && !ctx.Refs.DescribesOwnItem(to)
            && ctx.Symbols.Identify(to, NameClasses.Locale, report: true)?.Symbol is { } symbol)
            return new BoundSetLocale(categories, setsUserDefault, LocaleSetSource.LocaleName, symbol, null);
        // identifier-10: an elementary data item of category data-pointer (SR27) — the temporary item of an identifier that references
        // one (a function-identifier, an inline method invocation, ADDRESS OF), or a declared item.
        if (host.SendingId.Temporary(identifier, "SET LOCALE") is { } temporary)
        {
            if (temporary is BoundOperandError) return BoundRejected.Reported(ctx.Edition);
            if (temporary is not BoundFieldOperand { Place: var item })   // the value of an intrinsic function, or a counter register
                return NotADataPointer(toTextWritten, to?.Register() is not (null or SpecialRegister.None) ? "a counter register" : "an intrinsic function");
            return item.Item.Pic?.Category is PicCategory.Pointer
                ? new BoundSetLocale(categories, setsUserDefault, LocaleSetSource.SavedPointer, null, item)
                : NotADataPointer(toTextWritten, CategoryOf(item.Item));
        }
        if (to is null) return BoundRejected.Reported(ctx.Edition);   // a syntax error inside the identifier, reported by the parser
        if (ctx.Refs.Probe(to) is { } probe)
        {
            if (probe.Item.Pic?.Category is not PicCategory.Pointer) return NotADataPointer(toTextWritten, CategoryOf(probe.Item));
            if (host.Operand.ResolveSending(to) is var toAnswer && toAnswer.Place is not { } place)
                return toAnswer.Refusal(ctx.Edition);   // the resolver's answer
            return new BoundSetLocale(categories, setsUserDefault, LocaleSetSource.SavedPointer, null, place);
        }
        if (ctx.Refs.NamedItem(to) is not null) return host.Operand.ResolveSending(to).Refusal(ctx.Edition);   // identifier-10, whose description was refused
        // Neither: the ONE undeclared-locale-name diagnostic, with this site named (SR26).
        ctx.Data.SpecialNames.ResolveLocaleName(to, to.GetText(), $"{first} TO {toTextWritten}",
            ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.35.2 SR25", "§2023:14.9.39.3 SR26", y2014: "§2014:14.9.35.2 SR26")
            + " — locale-name-1 shall be specified in the LOCALE clause of the SPECIAL-NAMES paragraph; or "
            + ctx.Edition.Edition.CiteFrom2002("SR26", "SR27", y2014: "SR27")
            + " — identifier-10 shall reference an elementary data item of category data-pointer, and no such item is declared");
        return BoundRejected.Reported(ctx.Edition);
    }

    /// <summary><c>SET identifier-11 TO LOCALE {LC_ALL | USER-DEFAULT}</c> (ISO §2023:14.9.39 Format 12):
    /// identifier-11 shall be an elementary data item of category data-pointer (SR28 → COBOL1668); the words after TO
    /// are LOCALE and one of LC_ALL (GR26) and USER-DEFAULT (GR27); any other word, or a second one, is COBOL1666.</summary>
    internal BoundStatement BindSaveLocale(Core.SetLocaleStatementContext sl)
    {
        var words = sl.formatWord();                // [0] = LOCALE, [1] = LC_ALL | USER-DEFAULT
        bool userDefault = ctx.CobolWords.Is(words[1].GetText(), "USER-DEFAULT");
        if (words.Length != 2 || !userDefault && !ctx.CobolWords.Is(words[1].GetText(), "LC_ALL"))
        {
            using var _ = ctx.Edition.At(words.Length == 2 ? words[1] : words[2]);
            return BoundRejected.Report(ctx.Edition, DiagnosticArms.SetLocaleCategories.SaveLocaleFormatSavesWholeLocale,
                WrittenSource.Of(sl.setReceivingIdentifier()), string.Join(' ', words.Skip(1).Select(WrittenSource.Of)));
        }
        var target = sl.setReceivingIdentifier().dataReference();   // a data reference: BindSet refused any other form
        if (host.Receiving.ResolveReceiving(target) is not { } place) return BoundRejected.Reported(ctx.Edition);   // reported by the receiving chokepoint
        if (place.Item.Pic?.Category is not PicCategory.Pointer)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticArms.SetLocalePointerCategory.Identifier11ReferenceElementaryDataItem,
                WrittenSource.Of(target), userDefault ? "USER-DEFAULT" : "LC_ALL");
        }
        return new BoundSaveLocale(place, userDefault);
    }
}
