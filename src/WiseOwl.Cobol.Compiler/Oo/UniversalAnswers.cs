// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>What the universal dispatch of each class asks, for all classes of one resolution. The answer of a class builds on the answers of the classes below
/// it, so each is found once and kept: the work grows with the number of classes and names, whatever the shape of the inheritance.</summary>
internal sealed class UniversalAnswers(EditionInfo edition)
{
    private readonly Dictionary<(OoClassSymbol, ExternalizedMethodName, bool), IReadOnlyList<OoMethodSymbol>?> _answers = [];
    private readonly Dictionary<(OoClassSymbol, ExternalizedMethodName, bool), OoMethodSymbol?> _sections = [];
    private readonly Dictionary<(OoClassSymbol, bool), HashSet<ExternalizedMethodName>> _namesHere = [];

    /// <summary>What a class's own universal dispatch asks for a name it can answer (<see cref="OoClassSymbol.NamesAnsweredHere"/>), or null when
    /// the dispatch it inherits answers it. Several methods of the name an invocation can bind are asked here, in resolution order
    /// (<see cref="MethodRoster.Candidates"/>). One method that overrides none is asked here too. One that overrides another is
    /// delivered by C# dispatch from the section below, which calls <c>this.M(…)</c>, unless that section would ask it by another
    /// method's words: its descriptions differ (COBOL-2002 relates an override to its method by name, §2002:11.6.2 SR3, so its
    /// returning item can be of a subclass; the bound method's own descriptions are the ones §2002:14.8.22.3 GR7c compares), or the two do
    /// not check EC-OO-UNIVERSAL alike ("in both the activated method and the activating runtime element", §2023:14.9.23.4 GR7c).</summary>
    internal IReadOnlyList<OoMethodSymbol>? Of(OoClassSymbol cls, ExternalizedMethodName key, bool factory)
    {
        if (_answers.TryGetValue((cls, key, factory), out var known)) return known;
        return _answers[(cls, key, factory)] = Find(cls, key, factory);
    }

    private IReadOnlyList<OoMethodSymbol>? Find(OoClassSymbol cls, ExternalizedMethodName key, bool factory)
    {
        if (!_namesHere.TryGetValue((cls, factory), out var here)) _namesHere.Add((cls, factory), here = [.. cls.NamesAnsweredHere(factory)]);
        if (!here.Contains(key)) return null;
        var candidates = MethodRoster.Of(cls, factory).Candidates(key);
        if (candidates.Count > 1) return candidates;
        if (candidates is not [{ Standard: StandardMethod.None } only] || cls.SelfCallReach(0, only.Slot) is not { } bound) return null;
        if (ReferenceEquals(bound.Owner, cls) && cls.BaseCallReach(0, bound.Slot) is null) return [bound];
        return SectionBelow(cls, key, factory) is { } section && !AskedAlike(bound, section) ? [bound] : null;

        bool AskedAlike(OoMethodSymbol a, OoMethodSymbol b) =>
            a.Checking.OoUniversalChecking == b.Checking.OoUniversalChecking
            && a.Binding is { } x && b.Binding is { } y && x.Formals.Count == y.Formals.Count && (x.Returning is null) == (y.Returning is null)
            && x.SignatureItems.Zip(y.SignatureItems).All(p => OoConformance.SignatureDifference(p.First, p.Second, "", "", edition) is null);
    }

    /// <summary>The method whose section the dispatch below the class's own type asks, or null when there is none: a copy has one for a method that overrides
    /// nothing there.</summary>
    private OoMethodSymbol? SectionBelow(OoClassSymbol cls, ExternalizedMethodName key, bool factory)
    {
        if (_sections.TryGetValue((cls, key, factory), out var known)) return known;
        return _sections[(cls, key, factory)] = Find();

        OoMethodSymbol? Find()
        {
            var copies = cls.CopiedSuperclasses();
            for (int k = 1; k <= copies.Count; k++)
                if (copies[k - 1].OwnMethod(key, factory) is { } m && cls.CopyRenders(k, m) && cls.BaseCallReach(k, m.Slot) is null) return m;
            return cls.EmittedBase is { } b ? Of(b, key, factory)?[0] ?? SectionBelow(b, key, factory) : null;
        }
    }
}
