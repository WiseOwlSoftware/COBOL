// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// A level-88 condition-name (ISO §2023:13.18.4 / §2023:8.8.4.2.7 GR2): a named boolean predicate over a conditional variable
/// (its immediately superior data item). It owns no storage — referencing it tests whether the parent's current
/// value is among the condition's VALUE set (singletons and THRU ranges); <c>SET cond TO TRUE</c> moves the first
/// VALUE into the parent and <c>SET cond TO FALSE</c> moves <see cref="FalseValue"/> (DESIGN §3.5;
/// §2023:14.9.39.4 GR6/GR7). The compiler renders both forms over the parent's <see cref="Place"/>.
/// <para>⛔ ITS STATE IS EXACTLY WHAT §2023:13.18.63.2 FORMAT 3 PRINTS, and that is the invariant to keep: the format
/// has THREE operand-bearing constituents — the <c>literal-2 [THROUGH literal-3]</c> group, <c>[ IN
/// alphabet-name-1 ]</c> and <c>[ WHEN SET TO FALSE IS literal-4 ]</c> — and every one that the model failed to
/// carry takes a rule down with it (the alphabet, literal-4). A new field belongs
/// here AND in <see cref="CopyOnto"/>; <c>Condition88CloneDriftTests</c> enforces the second half.</para>
/// </summary>
public sealed class Condition88
{
    /// <summary>The condition-name as written in the source.</summary>
    public required string Name { get; init; }

    /// <summary><see cref="Name"/> as the declaring token wrote it, which a listing prints; null when the word is written as it is
    /// spelled (<see cref="DataItem.WrittenName"/>).</summary>
    public string? WrittenName { get; init; }

    /// <summary>The name a diagnostic prints: <see cref="WrittenName"/> when the declaring token wrote the word otherwise than its
    /// comparison spelling <see cref="Name"/> (a 2002 stand-in), else <see cref="Name"/>.</summary>
    public string DisplayName => WrittenName ?? Name;

    /// <summary>The words a diagnostic names this level-88 entry with: its condition-name, or, for a content-validation
    /// entry that writes none, the item it validates.</summary>
    internal string Subject => Name.Length == 0 ? $"the content-validation entry of '{Parent.DisplayName}'" : $"condition-name '{DisplayName}'";

    /// <summary>The conditional variable (the immediately superior data item the condition tests).</summary>
    public required DataItem Parent { get; init; }

    /// <summary>Where the level-88 entry is written (the resultant position of its level-number), which the finished symbol table
    /// carries (docs/rearchitecture/DESIGN-listing.md section 6.6); a copy stands where its template is written.</summary>
    public WiseOwl.Cobol.Editions.DiagnosticCursor DeclaredAt { get; init; }

    /// <summary>
    /// The VALUE set: each entry is a single value (<c>High</c> null) or an inclusive THRU range. The raw source
    /// text of each operand is kept (e.g. <c>"\"Y\""</c>, <c>5</c>, <c>-9</c>); the emitter decodes it against the
    /// parent's category. The first entry's <c>Low</c> is what <c>SET … TO TRUE</c> stores.
    /// </summary>
    public List<(string Low, string? High)> Values { get; } = [];

    /// <summary>The collating sequence alphabet-name-1 of the clause's <c>IN</c> phrase names, the identity of the carrier the one
    /// resolver made (<see cref="DataBindResult.RangeCollations"/>)
    /// (ISO §2023:13.18.63.2 formats 3 and 5 — <c>[ IN alphabet-name-1 ]</c> stands OUTSIDE the repeated literal group, so one
    /// alphabet governs the whole VALUE set), or null when the phrase is absent or was refused. §2023:14.7.8 GR2 makes it the collating sequence every THRU
    /// range in the set is evaluated in, overriding the no-phrase arm's implementor default — which for this
    /// compiler is the PROGRAM COLLATING SEQUENCE.
    /// <para>⛔ IT WAS PARSED AND DROPPED, which is a silent wrong answer rather than a missing
    /// feature: <c>88 X VALUE "M" THRU "A" IN AL</c> under an AL that reverses the alphabet answered NO for a
    /// value the range contains, because the range was weighed natively. The EVALUATE twin could not even be
    /// written. §2023:14.7.8's opening sentence — "This specification applies to THROUGH phrases specified in the VALUE
    /// clause and the EVALUATE statement" — is why both now resolve through the one
    /// <c>SpecialNamesBinder.TryResolveRangeAlphabet</c>, which hands this node its carrier: no name is looked up again
    /// (docs/rearchitecture/DESIGN-listing.md section 6.7.1, "Step 6b, slice 4").</para></summary>
    public RangeCollationId? Collation { get; set; }

    /// <summary>The clause writes <c>IN alphabet-name-1</c> and the phrase was refused (reported), so <see cref="Collation"/> is null and the order of the ranges is not known.</summary>
    public bool CollationRefused { get; set; }

    /// <summary>literal-4 of the clause's <c>[ WHEN SET TO FALSE IS literal-4 ]</c> phrase (ISO §2023:13.18.63.2
    /// format 3 — the bracket printed on the line after the IN phrase) as WRITTEN, in the same raw-operand-text
    /// convention as <see cref="Values"/>, or null when the phrase is absent. §2023:13.18.63.4 GR20 makes it the value
    /// <c>SET condition-name TO FALSE</c> places in the conditional variable — "<i>When a condition-name is
    /// referenced in a 'SET condition-name TO FALSE' statement, the value of literal-4 from the FALSE phrase is
    /// placed in the associated conditional-variable</i>" — and §2023:14.9.39.4 GR7 states the store itself, in the
    /// SAME words §2023:14.9.39.4 GR6 uses for the TRUE phrase, which is why the emitter has one store path and only
    /// this selector.
    /// <para>⛔ IT WAS THE THIRD OF FORMAT 3's THREE OPERAND-BEARING CONSTITUENTS AND THE ONLY ONE THE MODEL DID
    /// NOT CARRY. Being unmodelled, not merely unchecked, is what made both of its rules
    /// unreachable at once: §2023:13.18.63.3 SR27 had no literal-4 to compare against literal-2, so
    /// <c>88 CN VALUE 1 WHEN SET TO FALSE IS 1</c> compiled clean, and <c>SetBinder</c> had no value to store, so
    /// <c>SET … TO FALSE</c> could only stage LOUD. Storing it is therefore ONE change with two rule
    /// consequences, not two guards.</para></summary>
    public string? FalseValue { get; set; }

    /// <summary>What a diagnostic adds to the subject's name when it speaks of <see cref="FalseValue"/>.</summary>
    internal const string FalsePhraseSubject = " (WHEN SET TO FALSE)";

    /// <summary>Every literal the clause writes, in source order: each literal-2 and literal-3 (literal-5 and literal-6), then literal-4.
    /// §2023:13.18.63.3 SR2 to SR7 speak of "literals in the VALUE clause", so a rule on their class or category is asked of each of
    /// these; <see cref="Values"/> is the VALUE set alone.</summary>
    internal IEnumerable<(string Literal, bool IsFalseValue)> WrittenLiterals
    {
        get
        {
            foreach (var (low, high) in Values)
            {
                yield return (low, false);
                if (high is not null) yield return (high, false);
            }
            if (FalseValue is { } falseValue) yield return (falseValue, true);
        }
    }

    /// <summary>⛔ THE ONE COPIER of a condition-name onto a different conditional variable — a TYPEDEF clone
    /// (ISO §2023:13.18.58.4 GR1: "<i>the condition-names are part of the type</i>") and a SAME AS copy
    /// (§2023:13.18.49.4 GR2a) — and it lives HERE, next to the state, because a copier written at the call site is
    /// a list of fields that silently stops being exhaustive.
    /// <para>⛔ A CLONE THAT COPIES <see cref="Values"/> AND NOTHING ELSE LOSES THE IN PHRASE'S ALPHABET (<see cref="Collation"/>) — a SILENT WRONG ANSWER,
    /// since §2023:14.7.8 GR2's sequence reverting to the program default re-answers every THRU range the clone
    /// tests — and would lose <see cref="FalseValue"/> too. <c>TypeExpansion.CloneConditionOnto</c> copies every constituent
    /// §2023:13.18.63.2 Format 3 prints is carried here; <c>Condition88CloneDriftTests</c> fails if a field is added
    /// to this class and not to this method.</para>
    /// <para><paramref name="newParent"/> is the only thing that legitimately differs: the clone tests the
    /// CLONE's storage, not the template's.</para></summary>
    public Condition88 CopyOnto(DataItem newParent)
    {
        var c = new Condition88 { Name = Name, WrittenName = WrittenName, Parent = newParent, DeclaredAt = DeclaredAt, Collation = Collation,
            CollationRefused = CollationRefused, FalseValue = FalseValue };
        c.Values.AddRange(Values);
        c._clonedFrom = this;
        return c;
    }

    /// <summary>The condition-name <see cref="CopyOnto"/> reproduced this one from, or null for a written entry —
    /// the copy's provenance, never a constituent of Format 3 (so it is read-only and not "carried"). Followed to
    /// its end it names the WRITTEN definition the copy stands for, which ISO §2023:8.4.2.2.1 SR4's "any other
    /// definition of the name" is about (<c>TypeNames.WithLapsedTypeConditions</c>).</summary>
    public Condition88? ClonedFrom => _clonedFrom;
    private Condition88? _clonedFrom;
}
