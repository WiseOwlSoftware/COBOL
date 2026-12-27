// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The CANCEL statement (ISO §2023:14.9.5). Its operands name programs as CALL's do, so <see cref="CallTargetResolver"/> reads
/// them; the category rule of identifier-1 is CANCEL's own.</summary>
internal sealed class CancelBinder(BinderContext ctx, StatementBindContext host, CallTargetResolver program)
{
    /// <summary>Bind <c>CANCEL {literal|identifier}…</c> (ISO §2023:14.9.5, targets resolved like CALL's, §2023:8.4.6.3).</summary>
    public BoundStatement BindCancel(Core.CancelStatementContext cancel)
    {
        var targets = new List<(string?, BoundOperand?, string?)>();
        var order = host.OperandOrder.Operands();   // the targets, as written (§2023:14.6.4 GR7)
        foreach (var cancelTarget in cancel.cancelTarget())
        {
            var written = cancelTarget.sendingOperand()?.sendingIdentifier();   // absent when the target is a literal
            if (program.Literal1Of(cancelTarget.litProgramName1, written?.dataReference()) is { } lit)
            {
                // The one reader (national + hex admitted per §2023:14.9.5.3 SR2); a bad target reports and the loop continues,
                // so a statement with one illegal target does not discard its legal ones. A constant-name is
                // literal-1 too (§2023:13.10.3 SR2).
                if (program.ProgramName(lit, "CANCEL", new CallTargetResolver.ProgramNameRule("§2023:14.9.5.3 SR2", "§2002:14.8.5.2 SR2", "§2014:14.9.5.2 SR2"), "§1985:X.5.3.3 SR1") is { } pn)
                {
                    targets.Add((pn, null, null));
                    program.RecordProgramName(cancelTarget.litProgramName1, pn);
                }
            }
            else if (written is { } identifier1)
            {
                var dref = identifier1.dataReference();
                // §2023:14.9.5.2's third brace alternative: program-prototype-name-1. It has no
                // production of its own because it is spelled exactly like identifier-1, so the discrimination is
                // semantic and takes the same order the CALL twin takes: look the data reference up first (through
                // ReferenceResolver.NamedItem, which reports nothing), and only a word that is not a data item is
                // read as a prototype. §2023:14.9.5.4 GR1c then makes the prototype the identification of the program
                // to be canceled, and §2023:12.3.8.4 GR10 NOTE 1 says which name that is, literal-3 if the specifier
                // wrote AS, otherwise the prototype name. A prototype cancel is therefore a STATIC-name cancel,
                // the same bound shape literal-1 produces (GR1 b)); the run-time locate is GR2's. Below the edition that
                // has program-prototype-names the alternative does not exist (the CALL twin's spelling
                // (b)): the word is identifier-1, and the resolver refuses one that names no data item (§2023:8.4.2.1).
                var cWord = dref is not null && program.ProgramPrototypeNamesExist && ctx.Refs.NamedItem(dref) is null ? CallTargetResolver.BarePrototypeWord(dref) : null;
                if (cWord is not null)
                {
                    if (ctx.Symbols.Identify(cWord, NameClasses.ProgramPrototype, report: true)?.Symbol is { } cProto)
                    {
                        targets.Add((cProto.ExternalizedName, null, cProto.ScopePath));
                        continue;
                    }
                }
                // identifier-1 that references a temporary item, the CALL twin's arm: SR1 asks its category.
                var beforeTarget = host.Window.Mark;
                var computed = host.SendingId.Temporary(identifier1, "CANCEL");
                // §2023:14.9.5.3 SR1 and SR3 together: neither identifier-shaped alternative of the operand is available.
                if (computed is null && cWord is not null
                    && program.RefusedAsNeither(cWord, dref!, "CANCEL", ctx.Edition.Edition.CiteFrom2002("§2002:14.8.5.1", "§2023:14.9.5.2", y2014: "§2014:14.9.5.1")))
                    continue;
                if (computed is null && dref is not null)
                {
                    // A target that did not resolve is never dropped silently: a reported one keeps
                    // binding the rest for their diagnostics (the compile fails anyway); a deferred one refuses the
                    // statement, which would otherwise run and skip that target.
                    if (host.Operand.ResolveSending(dref) is var cr && cr.Outcome == RefOutcome.Deferred) return cr.Refusal(ctx.Edition);
                    if (cr.Place is not { } p) continue;   // already diagnosed by the resolver; keep binding the rest
                    computed = new BoundFieldOperand(p);
                }
                if (computed is null) continue;   // a syntax error inside the identifier, reported by the parser
                // §2023:14.9.5.3 SR1: "Identifier-1 shall be defined as an alphanumeric or
                // national data item". Not CALL's rule: §2023:14.9.4.3 SR1 also
                // admits program-pointer, so CANCEL carries its own descriptor; the one category
                // screen, OperandTargetRefusal, serves both.
                if (program.OperandTargetRefusal(computed) is { } targetFace)
                {
                    using (ctx.Edition.At(identifier1))
                        ctx.Edition.Error(DiagnosticArms.CancelTargetCategory.CancelTargetAdmitsAlphanumericNationalData,
                            WrittenSource.Of(identifier1), targetFace);
                    continue;
                }
                if (computed is BoundOperandError) continue;
                int at = targets.Count;
                targets.Add((null, computed, null));
                order.Bound(beforeTarget, targets[at].Item2, h => targets[at] = (null, h.Operand(targets[at].Item2!), null));
            }
        }
        order.Settle();
        return new BoundCancel([.. targets],
            DialectBehaviors.IsActive(DialectBehavior.CancelRefusesEveryActiveProgram, ctx.Edition.Edition.Year));
    }
}
