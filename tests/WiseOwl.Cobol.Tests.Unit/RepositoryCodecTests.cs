// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A REPOSITORY RECORD DECODES TO A DESCRIPTION NO COMPARATOR CAN TELL FROM ITS ORIGINAL (ISO §2023:8.13;
/// DESIGN-external-repository §6.3's invariant and §17.2's round trip). §2023:8.13 stores "the description of the
/// parameters of the source unit, if any, and the manner of receiving parameters (by reference or by value) and whether they
/// are optional or not" as the unit's signature, so a record is right exactly when <c>Decode(Of(unit))</c>, bound in the
/// publishing element's own scope, answers every question the binder asks of a description as the bound unit does: the
/// activation description both ways (<see cref="OoConformance.SignatureDifference"/>), the §2023:8.5.3.1 layout and type tests,
/// the widths, the host types, the normalized <c>PicInfo</c> equality and a restricted pointer's two restrictions — its TO
/// phrase and what it may contain, the identity of its decoded prototype's signature (§2023:6.4), so equal identities mean
/// "same signature", never "same name". <see cref="RoundTrip(BoundCompilation, BoundUnit)"/> is that check, shared with the corpus enumeration
/// (<see cref="RepositoryRoundTripCorpusTests"/>).
/// </summary>
public sealed class RepositoryCodecTests
{
    // Programs whose LINKAGE covers the description shapes §2023:6.3's table lists: an occurs-depending table, a REDEFINES, edited
    // and currency pictures, SIGN SEPARATE, SYNCHRONIZED LEFT and RIGHT, BLANK WHEN ZERO, JUSTIFIED, a strong TYPE, a pointer
    // restricted to that type, program-pointers restricted to a prototype that names itself (a finite graph of one row),
    // national, bit and float items, BY VALUE, OPTIONAL and RETURNING.
    internal const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PRTA IS PROTOTYPE.
               DATA DIVISION.
               LINKAGE SECTION.
               01 PP IS TYPEDEF USAGE PROGRAM-POINTER TO PRTA.
               01 A PIC 9(4).
               01 P TYPE PP.
               PROCEDURE DIVISION USING A P.
               END PROGRAM PRTA.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. RTONE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
               REPOSITORY.
                   PROGRAM PRTA.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 T1 TYPEDEF STRONG.
                  05 T1-A PIC X(3).
                  05 T1-B PIC S9(5)V99 COMP-3.
               01 PT IS TYPEDEF USAGE PROGRAM-POINTER TO PRTA.
               01 DT IS TYPEDEF USAGE POINTER TO T1.
               LINKAGE SECTION.
               01 G1.
                  05 G1-N PIC 9(2).
                  05 G1-T OCCURS 1 TO 5 DEPENDING ON G1-N.
                     10 G1-X PIC X(2) JUSTIFIED RIGHT.
               01 G2.
                  05 G2-A PIC X(4).
                  05 G2-B REDEFINES G2-A PIC 9(4).
                  05 G2-C PIC ZZ9.99 BLANK WHEN ZERO.
                  05 G2-D PIC UUU9.99.
                  05 G2-S PIC S9(4) SIGN LEADING SEPARATE.
                  05 G2-Y PIC 9(4) COMP SYNC LEFT.
                  05 G2-Z PIC 9(4) COMP SYNC RIGHT.
               01 F3 TYPE T1.
               01 F4 TYPE PT.
               01 F5 TYPE DT.
               01 F6 PIC N(4).
               01 F7 PIC 1(8) USAGE BIT.
               01 F8 USAGE FLOAT-LONG.
               01 F9 PIC S9(4) BINARY.
               01 R1 PIC S9(9) BINARY.
               PROCEDURE DIVISION USING G1 G2 F3 F4 F5 F6 F7 F8
                   BY VALUE F9 RETURNING R1.
                   GOBACK.
               END PROGRAM RTONE.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. RTTWO.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   LOCALE FR IS "fr_FR".
               DATA DIVISION.
               LINKAGE SECTION.
               01 H1 PIC X(8).
               01 H2 PIC 9(3) COMP-5.
               01 H3 PIC +ZZZ9.99 LOCALE IS FR SIZE IS 12.
               PROCEDURE DIVISION USING H1 OPTIONAL H2 H3
                   RAISING EC-USER-LIMIT EC-USER-RTTWO.
                   GOBACK.
               END PROGRAM RTTWO.
               """;

    [Fact]
    public void EveryOutermostUnit_RoundTripsThroughItsRecord()
    {
        var comp = Bind(Source, 2023);
        var checkedUnits = RoundTripAll(comp);
        Assert.Equal(["PRTA", "RTONE", "RTTWO"], checkedUnits);
    }

    [Theory]   // §2002:8.13 lists the same facts as §2023:8.13.
    [InlineData(2002)]
    [InlineData(2023)]
    public void TheRecord_StatesTheUnitFactsSection813Lists(int edition)
    {
        var comp = Bind(Source, edition);
        var record = RecordOf(comp, comp.Units.Single(u => u.Name == "RTONE"));
        Assert.Equal(WiseOwl.Cobol.Runtime.Repository.RepositoryUnitKind.Program, record.Kind);
        Assert.Equal(RepositoryRecord.CobolEntryConvention, record.EntryConvention);
        Assert.Contains(record.Currencies, c => c.Symbol == 'U' && c.Text == "EUR");
        Assert.Equal(9, record.Formals.Count);
        Assert.Equal(WiseOwl.Cobol.Runtime.Repository.PassingMode.Value, record.Formals[8].Mode);
        Assert.NotNull(record.Returning);
        // The type declarations the descriptions name are rows: T1 (F3's type and F5's restriction), PT (F4's type) and
        // DT (F5's type); PRTA, which F4 and PRTA's own P name, is one prototype row naming itself — and PP, the type of
        // PRTA's formal P, which PRTA declares and RTONE does not (§2023:8.13 "type declarations required for the description of
        // parameters"): a referenced prototype's formals are described with ITS declarations (DataItem.TypeDeclaration).
        Assert.Equal(["DT", "PP", "PT", "T1"], record.TypeDeclarations.Select(t => t.Name!).Order(StringComparer.Ordinal));
        int t1 = record.TypeDeclarations.Select((t, i) => (t, i)).Single(x => x.t.Name == "T1").i;
        int pp = record.TypeDeclarations.Select((t, i) => (t, i)).Single(x => x.t.Name == "PP").i;
        Assert.Equal(t1, record.Formals[2].Description.TypeDeclaration);
        Assert.Single(record.ReferencedPrototypes);
        Assert.Equal(0, record.Formals[3].Description.Pic!.RestrictedPrototype);
        Assert.Equal(0, record.ReferencedPrototypes[0].Formals[1].Description.Pic!.RestrictedPrototype);
        Assert.Equal(pp, record.ReferencedPrototypes[0].Formals[1].Description.TypeDeclaration);
        Assert.Equal(t1, record.Formals[4].Description.Pic!.RestrictedTypeDeclaration);
        var two = RecordOf(comp, comp.Units.Single(u => u.Name == "RTTWO"));
        Assert.True(two.Formals[1].Optional);
        // §2002:8.13 "the exceptions that may be raised by the runtime element, if any" and "any external locale identification for
        // locales associated with formal parameters or returning items of the source unit": the literal of the LOCALE clause the
        // formal's PICTURE names, not the locale-name.
        Assert.Equal([new RaisingRecord(RepositoryRaisingKind.ExceptionName, "EC-USER-LIMIT", Factory: false),
            new RaisingRecord(RepositoryRaisingKind.ExceptionName, "EC-USER-RTTWO", Factory: false)], two.Raising);
        Assert.Equal(("fr_FR", true, 12), LocaleOf(two.Formals[2].Description));
        Assert.Empty(record.Raising);
        Assert.Null(record.Formals[0].Description.Pic?.LocaleEdit);
    }

    private static (string? External, bool FromLiteral, int Size) LocaleOf(DescriptionRecord description)
    {
        var edit = description.Pic!.LocaleEdit;
        Assert.NotNull(edit);
        return (edit.External, edit.FromLiteral, edit.Size);
    }

    // A class and an interface whose records cover what ISO §2023:8.13 lists for them: "the object properties of the source unit"
    // (an object property from a PROPERTY clause, a factory property, an interface's GET PROPERTY prototype) and "the methods
    // contained in the source unit, if any, and details about the method's externalized name, parameters, returning item, and
    // entry convention" (a BY VALUE formal and a RETURNING item, an OPTIONAL formal, a factory method returning an object
    // reference); the superclass and the implemented interface as identities, an AS name, DECIMAL-POINT IS COMMA; and a
    // method formal typed by the object's TYPEDEF and one typed by the METHOD's own (ISO §2023:11.7.4 GR5: the method's
    // declaration is the one its word refers to); a method whose header names an exception and a class it may raise, and a formal and
    // a returning item edited by two locales ("any external locale identification for locales associated with formal parameters or
    // returning items").
    internal const string OoSource = """
               IDENTIFICATION DIVISION.
               INTERFACE-ID. ROI.
               PROCEDURE DIVISION.
               METHOD-ID. SCALE.
               DATA DIVISION.
               LINKAGE SECTION.
               01 LK-N PIC S9(5)V99 COMP-3.
               01 LK-R PIC S9(7)V99 COMP-3.
               PROCEDURE DIVISION USING BY VALUE LK-N RETURNING LK-R.
               END METHOD SCALE.
               METHOD-ID. GET PROPERTY TAG.
               DATA DIVISION.
               LINKAGE SECTION.
               01 LK-T PIC X(4).
               PROCEDURE DIVISION RETURNING LK-T.
               END METHOD.
               END INTERFACE ROI.

               IDENTIFICATION DIVISION.
               CLASS-ID. ROC AS "RO-CLASS" INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   DECIMAL-POINT IS COMMA
                   LOCALE FR IS "fr_FR"
                   LOCALE US IS "en_US".
               REPOSITORY.
                   CLASS BASE
                   INTERFACE ROI.
               IDENTIFICATION DIVISION.
               FACTORY.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 F-COUNT PIC 9(4) VALUE 0 PROPERTY.
               PROCEDURE DIVISION.
               METHOD-ID. MAKE.
               DATA DIVISION.
               LINKAGE SECTION.
               01 LK-O USAGE OBJECT REFERENCE ROC.
               PROCEDURE DIVISION RETURNING LK-O.
                   INVOKE SELF "NEW" RETURNING LK-O.
                   ADD 1 TO F-COUNT.
                   GOBACK.
               END METHOD MAKE.
               END FACTORY.
               IDENTIFICATION DIVISION.
               OBJECT. IMPLEMENTS ROI.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 OT TYPEDEF.
                  05 OT-A PIC X(2).
                  05 OT-B PIC 9(3).
               01 TAG PIC X(4) VALUE "ROC1" PROPERTY.
               PROCEDURE DIVISION.
               METHOD-ID. SCALE.
               DATA DIVISION.
               LINKAGE SECTION.
               01 LK-N PIC S9(5)V99 COMP-3.
               01 LK-R PIC S9(7)V99 COMP-3.
               PROCEDURE DIVISION USING BY VALUE LK-N RETURNING LK-R.
                   COMPUTE LK-R = LK-N * 2.
                   GOBACK.
               END METHOD SCALE.
               METHOD-ID. FILL-IN.
               DATA DIVISION.
               LOCAL-STORAGE SECTION.
               01 MT TYPEDEF PIC X(6).
               LINKAGE SECTION.
               01 LK-G TYPE OT.
               01 LK-M TYPE MT.
               01 LK-F PIC +ZZZ9.99 LOCALE IS FR SIZE IS 12.
               01 LK-U PIC +ZZZ9.99 LOCALE IS US SIZE IS 14.
               PROCEDURE DIVISION USING LK-G OPTIONAL LK-M LK-F RETURNING LK-U
                   RAISING EC-USER-LIMIT FACTORY OF ROC.
                   MOVE "AB" TO OT-A OF LK-G.
                   MOVE 7 TO OT-B OF LK-G.
                   GOBACK.
               END METHOD FILL-IN.
               END OBJECT.
               END CLASS ROC.

               IDENTIFICATION DIVISION.
               PROGRAM-ID. ROMAIN.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS ROC AS "RO-CLASS"
                   INTERFACE ROI
                   PROPERTY TAG.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 O USAGE OBJECT REFERENCE ROC.
               01 I USAGE OBJECT REFERENCE ROI.
               01 N PIC S9(5)V99 COMP-3 VALUE 1.25.
               01 R PIC S9(7)V99 COMP-3.
               01 R-D PIC -9(7).99.
               PROCEDURE DIVISION.
                   INVOKE ROC "MAKE" RETURNING O.
                   SET I TO O.
                   INVOKE I "SCALE" USING BY VALUE N RETURNING R.
                   MOVE R TO R-D.
                   DISPLAY "R=" R-D " TAG=" TAG OF I.
                   STOP RUN.
               END PROGRAM ROMAIN.
        """;

    /// <summary><see cref="OoSource"/> in the order the COBOL-2002 SPECIAL-NAMES format prints its clauses: LOCALE before DECIMAL-POINT
    /// (§2002:12.2.6.1), where §2023:12.3.7.2 prints it after.</summary>
    private static string OoSource2002 => OoSource
        .Replace("DECIMAL-POINT IS COMMA\n", "", StringComparison.Ordinal)
        .Replace("LOCALE US IS \"en_US\".", "LOCALE US IS \"en_US\"\n                   DECIMAL-POINT IS COMMA.", StringComparison.Ordinal);

    [Theory]   // §2002:8.13 lists the same facts as §2023:8.13.
    [InlineData(2002)]
    [InlineData(2023)]
    public void AClassAndAnInterfaceRecord_StateTheFactsSection813Lists(int edition)
    {
        var comp = Bind(edition == 2002 ? OoSource2002 : OoSource, edition);
        var records = OoRecordsOf(comp).Select(r => r.Record).ToList();
        var iface = records.Single(r => r.Kind == WiseOwl.Cobol.Runtime.Repository.RepositoryUnitKind.Interface);
        var cls = records.Single(r => r.Kind == WiseOwl.Cobol.Runtime.Repository.RepositoryUnitKind.Class);

        Assert.Equal(("ROI", "ROI"), (iface.Name, iface.ExternalizedName));
        Assert.Equal(["SCALE", "TAG"], iface.Class!.Methods.Select(m => m.ExternalizedName));
        Assert.Equal(WiseOwl.Cobol.Runtime.Repository.PassingMode.Value, iface.Class.Methods[0].Formals.Single().Mode);
        Assert.NotNull(iface.Class.Methods[0].Returning);
        Assert.Equal(new PropertyRecord("TAG", "TAG", IsFactory: false, Get: true, Set: false), iface.Class.Properties.Single());
        Assert.Null(iface.Class.FactoryType);

        Assert.Equal(("ROC", "RO-CLASS"), (cls.Name, cls.ExternalizedName));
        Assert.True(cls.DecimalPointIsComma);
        var c = cls.Class!;
        Assert.Equal(["WiseOwl.Cobol.Runtime.BASE"], c.Superclasses);
        Assert.True(c.Carried);   // not FINAL, so referenced through its class interfaces (docs/OO_DESIGN.md, R3)
        Assert.Equal(["ROI"], c.Implements);
        Assert.Empty(c.FactoryImplements);
        Assert.Equal(comp.ClassUnits.Single().Symbol.FactoryClrName.Name, c.FactoryType);
        Assert.Equal([new PropertyRecord("TAG", "TAG", false, true, true), new PropertyRecord("F-COUNT", "F-COUNT", true, true, true)], c.Properties);
        // The object roster, then the factory roster; an accessor carries its property's externalized name (ISO §2023:12.3.8.4 GR2).
        Assert.Equal([("SCALE", false), ("FILL-IN", false), ("TAG", false), ("TAG", false), ("MAKE", true), ("F-COUNT", true), ("F-COUNT", true)],
            c.Methods.Select(m => (m.ExternalizedName, m.IsFactory)));
        Assert.All(c.Methods, m => Assert.Equal(RepositoryRecord.CobolEntryConvention, m.EntryConvention));
        var fill = c.Methods.Single(m => m.Name == "FILL-IN");
        Assert.True(fill.Formals[1].Optional);
        // §2002:8.13 "the exceptions that may be raised by the runtime element" (a class by its externalized name) and "any external
        // locale identification", each method's own.
        Assert.Equal([new RaisingRecord(RepositoryRaisingKind.ExceptionName, "EC-USER-LIMIT", Factory: false),
            new RaisingRecord(RepositoryRaisingKind.ObjectClass, "RO-CLASS", Factory: true)], fill.Raising);
        Assert.Equal(("fr_FR", true, 12), LocaleOf(fill.Formals[2].Description));
        Assert.Equal(("en_US", true, 14), LocaleOf(fill.Returning!));
        Assert.All(c.Methods.Where(m => m.Name != "FILL-IN"), m => Assert.Empty(m.Raising));
        Assert.Equal(["OT", "MT"], cls.TypeDeclarations.Select(t => t.Name!));
        Assert.Equal(0, fill.Formals[0].Description.TypeDeclaration);   // OT, the object's
        Assert.Equal(1, fill.Formals[1].Description.TypeDeclaration);   // MT, the method's own
        Assert.Equal(WiseOwl.Cobol.Runtime.Control.ObjectReferenceKind.ObjectClass, c.Methods.Single(m => m.Name == "MAKE").Returning!.Pic!.ObjectRefKind);
        Assert.Equal("RO-CLASS", c.Methods.Single(m => m.Name == "MAKE").Returning!.Pic!.ObjectRefIdentity);

        Assert.Equal(["ROMAIN", "ROI", "ROC"], RoundTripAll(comp));
    }

    // A formal whose OCCURS DEPENDING ON object is QUALIFIED because its name is not unique in the record (ISO §2023:8.4.2.2.3
    // SR1: "uniqueness shall be established through a sequence of qualifiers that precludes any ambiguity of reference"),
    // and one whose REDEFINES chain repeats a name: `X REDEFINES X` names the first X, and so does `C REDEFINES X`
    // (§2023:13.18.44.3 SR7: "Multiple redefinitions of the same storage area shall each specify as data-name-2 the data-name of
    // the entry that originally defined the area"; NOTE 1: "If data-name-2 is not unique, no ambiguity of reference exists
    // because of the required placement of the REDEFINES clause"). A record that keeps either link as a bare word decodes it
    // to whichever entry of that name a lookup meets first, so the decoded twin is not the bound item.
    internal const string AmbiguousNamesSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. RTQUAL.
               DATA DIVISION.
               LINKAGE SECTION.
               01 REC.
                  05 A.
                     10 N PIC 99.
                  05 B.
                     10 N PIC 99.
                  05 T PIC X OCCURS 1 TO 10 DEPENDING ON N OF B.
               01 RDF.
                  05 X PIC X(4).
                  05 X REDEFINES X PIC 9(4).
                  05 C REDEFINES X PIC X(4).
               PROCEDURE DIVISION USING REC RDF.
                   GOBACK.
               END PROGRAM RTQUAL.
               """;

    /// <summary>Both links of <see cref="AmbiguousNamesSource"/> decode to the entry the binder resolved — the second N (the
    /// one in B) and the first X: the record names a DEPENDING ON object by its position in the description's tree, and the
    /// decoder finds a REDEFINES object by the binder's own placement rule (<see cref="DataItem.RedefinedEntry"/>).</summary>
    [Fact]
    public void AQualifiedDependingOnObject_AndARepeatedRedefinesName_DecodeToTheBoundEntries()
    {
        var comp = Bind(AmbiguousNamesSource, 2023);
        var unit = comp.Units.Single(u => u.Name == "RTQUAL");
        var record = RecordOf(comp, unit);
        Assert.Equal(4, record.Formals[0].Description.Children[2].Table!.DependingEntry);   // REC 0, A 1, N 2, B 3, N 4
        var decoded = RepositoryCodec.Decode(record);
        var t = decoded.Formals[0].Item.Children[2];
        Assert.Same(decoded.Formals[0].Item.Children[1].Children[0], t.OccursSpec!.Depending);
        var rdf = decoded.Formals[1].Item;
        Assert.Same(rdf.Children[0], rdf.Children[1].RedefinesTarget);
        Assert.Same(rdf.Children[0], rdf.Children[2].RedefinesTarget);
        Assert.Equal(["RTQUAL"], RoundTripAll(comp));
    }

    // A COBOL-2002 DEPENDING ON object written with a subscript that is not a literal (§2002:13.16.36.2 SR2: "Data-name-1 and data-name-2
    // may be qualified"; a subscript of any form, §2002:8.4.1.2.1): the table's count is the occurrence the subscript names when the table
    // is referenced (§2002:13.16.36.3 GR7), which a record cannot name, though the counter table is in the record.
    internal const string RunTimeDependingSource = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. RTODO.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 N1 PIC 9 VALUE 1.
               LINKAGE SECTION.
               01 TBL.
                  05 CNT PIC 9 OCCURS 2.
                  05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (N1).
               PROCEDURE DIVISION USING TBL.
                   GOBACK.
               END PROGRAM RTODO.
               """;

    /// <summary>A DEPENDING ON object whose occurrence is read at run time is published as outside the record, with no entry and no
    /// subscripts (<c>RepositoryCodec.Table</c>): the record cannot name the subscript's item. The decoded table has no DEPENDING ON link,
    /// which is that publishing's one difference (the link test of <see cref="RoundTrip(BoundCompilation, BoundUnit)"/> sees it); the
    /// signature comparators, the widths and the decoded signature are the bound unit's.</summary>
    [Fact]
    public void ARunTimeSubscriptedDependingOnObject_IsPublishedOutsideTheRecord()
    {
        var comp = Bind(RunTimeDependingSource, 2002);
        var unit = comp.Units.Single(u => u.Name == "RTODO");
        var record = RecordOf(comp, unit);
        var table = record.Formals[0].Description.Children[1].Table!;
        Assert.Equal(OccursRecord.OutsideTheRecord, table.Depending);
        Assert.Null(table.DependingEntry);
        Assert.Empty(table.DependingSubscripts);
        var decoded = DecodeInOwnScope(comp, record);
        var bound = unit.Data.Linkage.Formals[0].Item;
        var twin = decoded.Formals[0].Item;
        Assert.Null(OoConformance.SignatureDifference(bound, twin, "original", "decoded", EditionInfo.Latest));
        Assert.Null(OoConformance.SignatureDifference(twin, bound, "decoded", "original", EditionInfo.Latest));
        Assert.Equal(bound.ByteWidth, twin.ByteWidth);
        Assert.Null(twin.Children[1].OccursSpec!.Depending);
        Assert.True(PrototypeSignatures.Same(new CalleeSignature(unit.Data.Linkage.Formals, unit.Data.Linkage.Returning), decoded.Signature));
    }

    /// <summary>A REDEFINES chain ISO §2023:13.18.44.3 SR7 forbids ("Multiple redefinitions of the same storage area shall each
    /// specify as data-name-2 the data-name of the entry that originally defined the area") is COBOL1656, an error strict
    /// and a warning under --permissive, where the binder links the nearest same-named candidate because every candidate is
    /// itself a redefinition. The renderer publishes that link, so the decoder asks the same rule, both halves
    /// (<see cref="DataItem.RedefinedEntry"/>), and decodes `C` over `B`, never refusing a record of an accepted program.</summary>
    [Fact]
    public void APermissiveRedefinesChain_DecodesToTheBoundEntry()
    {
        var comp = Bind("""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. RCHAIN.
               DATA DIVISION.
               LINKAGE SECTION.
               01 REC.
                  05 A PIC X(4).
                  05 B REDEFINES A PIC 9(4).
                  05 C REDEFINES B PIC X(4).
               PROCEDURE DIVISION USING REC.
                   GOBACK.
               END PROGRAM RCHAIN.
               """, 2023, permissive: true);
        var bound = comp.Units.Single(u => u.Name == "RCHAIN").Data.Linkage.Formals[0].Item;
        Assert.Same(bound.Children[1], bound.Children[2].RedefinesTarget);
        var decoded = RepositoryCodec.Decode(RecordOf(comp, comp.Units.Single(u => u.Name == "RCHAIN")));
        var rec = decoded.Formals[0].Item;
        Assert.Same(rec.Children[0], rec.Children[1].RedefinesTarget);
        Assert.Same(rec.Children[1], rec.Children[2].RedefinesTarget);
        Assert.Equal(["RCHAIN"], RoundTripAll(comp));

        // The one record the rule leaves undecodable is one no compilation writes: a word naming no preceding sibling.
        var record = RecordOf(comp, comp.Units.Single(u => u.Name == "RCHAIN"));
        var d = record.Formals[0].Description;
        var unnamed = record with
        {
            Formals = new([record.Formals[0] with { Description = d with { Children = new([d.Children[0], d.Children[1], d.Children[2] with { RedefinesTarget = "Z" }]) } }]),
        };
        var e = Assert.Throws<RepositoryRecordException>(() => RepositoryCodec.Decode(unnamed));
        Assert.Contains("'C' REDEFINES 'Z', which names no preceding sibling", e.Message);
    }

    [Fact]
    public void TwoEncodingsOfOneUnit_AreEqual()
    {
        var comp = Bind(Source, 2023);
        var unit = comp.Units.Single(u => u.Name == "RTONE");
        Assert.Equal(RecordOf(comp, unit), RecordOf(comp, unit));
    }

    /// <summary>⛔ THE BACKEND READS THE RECORD THE BINDER WROTE (DESIGN-codegen-backend §2.2). Under
    /// <c>--repository-update on</c> every unit the module publishes carries, on the bound compilation, exactly the record the
    /// encoder writes for it — each entry unit, each class and each interface — and no other unit carries one; with the option
    /// off the compilation says so and no unit carries a record, so a backend emits the identities alone.</summary>
    [Fact]
    public void TheBoundCompilation_CarriesEachPublishedUnitsRecord_OnlyWhenItUpdatesTheRepository()
    {
        var on = Bind(Source, 2023);
        Assert.True(on.PublishesSignatures);
        Assert.Equal(["PRTA", "RTONE", "RTTWO"], on.EntryUnits.Select(u => u.Name));
        Assert.All(on.EntryUnits, u => Assert.Equal(RecordOf(on, u), u.Record));
        Assert.All(on.Units.Except(on.EntryUnits), u => Assert.Null(u.Record));

        var oo = Bind(OoSource, 2023);
        Assert.NotEmpty(oo.ClassUnits);
        Assert.All(oo.ClassUnits, c => Assert.Equal(RecordOf(oo, c), c.Record));
        Assert.Equal(oo.Interfaces.ToHashSet(), oo.InterfaceRecords.Keys.ToHashSet());
        Assert.All(oo.Interfaces, i => Assert.Equal(RecordOf(oo, i), oo.InterfaceRecords[i]));

        var off = Bind(OoSource, 2023, repositoryUpdate: false);
        Assert.False(off.PublishesSignatures);
        Assert.All(off.Units, u => Assert.Null(u.Record));
        Assert.All(off.ClassUnits, c => Assert.Null(c.Record));
        Assert.Empty(off.InterfaceRecords);
    }

    /// <summary>§2023:6.4 part 3 and §17.2's perturbation: a record whose referenced prototype lost a formal does not have its
    /// original's signature, so what its decoded pointer may contain, the identity of that signature, differs.</summary>
    [Fact]
    public void ARecordThatDroppedAReferencedPrototypesFormal_FailsTheRoundTrip()
    {
        var comp = Bind(Source, 2023);
        var unit = comp.Units.Single(u => u.Name == "RTONE");
        var record = RecordOf(comp, unit);
        var row = record.ReferencedPrototypes[0];
        var perturbed = record with
        {
            ReferencedPrototypes = new([row with { Formals = new([row.Formals[0]]) }]),
        };
        var decoded = RepositoryCodec.Decode(perturbed);
        var original = unit.Data.Linkage.Formals[3].Item;
        Assert.False(PrototypeSignatures.Same(original.RestrictedPrototype!.Signature, decoded.Prototypes[0].Signature));
        Assert.NotEqual(original.PointerRestrictionIdentity, decoded.Formals[3].Item.PointerRestrictionIdentity);
        Assert.StartsWith(PrototypeSignatures.CanonicalPrefix, decoded.Formals[3].Item.PointerRestrictionIdentity);
    }

    /// <summary>§17.2's perturbation: a DATA-NAME is recorded and never compared (ISO §2023:13.7.3 SR2), a TYPE-NAME is compared
    /// (§2023:8.5.3.1: "Two type declarations are considered equivalent when they have the same type-name").</summary>
    [Fact]
    public void ADataNameChange_IsInert_AndATypeNameChange_IsSeen()
    {
        var comp = Bind(Source, 2023);
        var unit = comp.Units.Single(u => u.Name == "RTONE");
        var record = RecordOf(comp, unit);
        var g2 = record.Formals[1];
        var renamed = record with
        {
            Formals = new([.. record.Formals.Select(f => f == g2
                ? f with { Name = "OTHER", Description = f.Description with { Name = "OTHER", Children = new([.. f.Description.Children.Select(c => c with { Name = c.Name + "-X", RedefinesTarget = c.RedefinesTarget is { } t ? t + "-X" : null })]) } }
                : f)]),
        };
        var decoded = RepositoryCodec.Decode(renamed);
        Assert.True(PrototypeSignatures.Same(new CalleeSignature(unit.Data.Linkage.Formals, unit.Data.Linkage.Returning), decoded.Signature));

        var f3 = record.Formals[2];
        var retyped = record with
        {
            Formals = new([.. record.Formals.Select(f => f == f3 ? f with { Description = f.Description with { TypeName = "T2" } } : f)]),
        };
        var decodedRetyped = RepositoryCodec.Decode(retyped);
        Assert.False(StrongTypeModel.SameType(unit.Data.Linkage.Formals[2].Item, decodedRetyped.Formals[2].Item, EditionInfo.Latest));
        Assert.False(PrototypeSignatures.Same(new CalleeSignature(unit.Data.Linkage.Formals, unit.Data.Linkage.Returning), decodedRetyped.Signature));
    }

    /// <summary>§2023:15.3: a record the decoder cannot bind is a typed refusal naming the record, never an index fault or a
    /// cycle: an index past its table, and an OCCURS DEPENDING ON object ISO §2023:13.18.38.3 SR17 forbids ("Data-name-1 shall
    /// describe an integer") — here the group that holds the table, the shape whose link a consumer would follow
    /// without end.</summary>
    [Fact]
    public void AMalformedRecord_IsRefusedByName()
    {
        var comp = Bind(Source, 2023);
        var record = RecordOf(comp, comp.Units.Single(u => u.Name == "RTONE"));
        var f4 = record.Formals[3];
        var pastTheTable = record with
        {
            Formals = new([.. record.Formals.Select(f => f == f4
                ? f with { Description = f.Description with { Pic = f.Description.Pic! with { RestrictedPrototype = 7 } } }
                : f)]),
        };
        var e = Assert.Throws<RepositoryRecordException>(() => RepositoryCodec.Decode(pastTheTable));
        Assert.Contains("RTONE", e.Message);
        Assert.Contains("index 7", e.Message);

        var g1 = record.Formals[0];
        var table = g1.Description.Children[1];
        var cyclic = record with
        {
            Formals = new([.. record.Formals.Select(f => f == g1
                ? f with { Description = f.Description with { Children = new([f.Description.Children[0], table with { Table = table.Table! with { Depending = "G1", DependingEntry = 0 } }]) } }
                : f)]),
        };
        e = Assert.Throws<RepositoryRecordException>(() => RepositoryCodec.Decode(cyclic));
        Assert.Contains("DEPENDING ON 'G1'", e.Message);
        Assert.Contains("SR17", e.Message);

        // The DEPENDING ON object's position and its word are one fact written twice: a record whose two disagree, that
        // names a word of the record with no position, or a position past the tree is one the renderer cannot have written.
        foreach (var (occurs, detail) in new (OccursRecord, string)[]
        {
            (table.Table! with { DependingEntry = 0 }, "which entry 0 ('G1') is not"),
            (table.Table! with { DependingEntry = null }, "with entry none"),
            (table.Table! with { Depending = OccursRecord.OutsideTheRecord }, "DEPENDING ON '<outside>' with entry 1"),
            (table.Table! with { DependingEntry = 9 }, "index 9"),
        })
        {
            var malformed = record with
            {
                Formals = new([.. record.Formals.Select(f => f == g1
                    ? f with { Description = f.Description with { Children = new([f.Description.Children[0], table with { Table = occurs }]) } }
                    : f)]),
            };
            e = Assert.Throws<RepositoryRecordException>(() => RepositoryCodec.Decode(malformed));
            Assert.Contains(detail, e.Message);
        }
    }

    // ── the shared round-trip check (also the corpus enumeration's) ─────────────────────────────────────────────────

    /// <summary>Round-trip every outermost program, function and prototype unit of <paramref name="comp"/>, and every method
    /// of every class and interface (<see cref="OoRecordsOf"/>); returns the names checked.</summary>
    internal static IReadOnlyList<string> RoundTripAll(BoundCompilation comp)
    {
        var names = new List<string>();
        foreach (var unit in comp.Units.Where(u => u.Parent is null))
        {
            RoundTrip(comp, unit);
            names.Add(unit.Name);
        }
        foreach (var (record, methods) in OoRecordsOf(comp))
        {
            var decoded = DecodeInOwnScope(comp, record);
            Assert.Equal(methods.Count, decoded.Methods.Count);
            for (int i = 0; i < methods.Count; i++)
                RoundTrip($"{record.Name} {methods[i].SourceName}", methods[i].Binding!.Formals.Select(f => (f.Item, f.Position, f.ByValue, f.Optional)).ToList(),
                    methods[i].Binding!.Returning, decoded.Methods[i].Formals, decoded.Methods[i].Returning);
            names.Add(record.Name);
        }
        return names;
    }

    /// <summary>Every interface's and every class's record (<see cref="RepositoryCodec.Of(OoInterfaceSymbol, DataBinder, ExpansionIdentity?)"/>,
    /// <see cref="RepositoryCodec.Of(OoClassUnit, DataBinder, ExpansionIdentity?, CarriedDefinition?)"/>), each with the methods its record lists in their order — the object
    /// roster, then the factory roster — after checking that two encodings of it are equal.</summary>
    internal static IEnumerable<(RepositoryRecord Record, IReadOnlyList<OoMethodSymbol> Methods)> OoRecordsOf(BoundCompilation comp)
    {
        foreach (var iface in comp.Interfaces)
        {
            var record = RecordOf(comp, iface);
            Assert.Equal(record, RecordOf(comp, iface));
            yield return (record, iface.Prototypes);
        }
        foreach (var cls in comp.ClassUnits)
        {
            var record = RecordOf(comp, cls);
            Assert.Equal(record, RecordOf(comp, cls));
            yield return (record, [.. cls.Symbol.Methods, .. cls.Symbol.FactoryMethods]);
        }
    }

    /// <summary>§2023:6.3's invariant for one unit: <c>Decode(Of(unit))</c> is indistinguishable from the unit's LINKAGE to every
    /// comparator and derived quantity.</summary>
    internal static void RoundTrip(BoundCompilation comp, BoundUnit unit)
    {
        var record = RecordOf(comp, unit);
        Assert.Equal(record, RecordOf(comp, unit));
        var decoded = DecodeInOwnScope(comp, record);
        var formals = unit.Data.Linkage.Formals;
        RoundTrip(unit.Name, formals.Select(f => (f.Item, f.Position, f.ByValue, f.Optional)).ToList(), unit.Data.Linkage.Returning,
            decoded.Formals, decoded.Returning);
        Assert.True(PrototypeSignatures.Same(new CalleeSignature(formals, unit.Data.Linkage.Returning), decoded.Signature),
            $"{unit.Name}: the decoded signature is not the same as the unit's (PrototypeSignatures.Same)");
    }

    /// <summary><paramref name="record"/> decoded in the publishing group's own scope: each class and interface identity it names
    /// takes the group's own facts (<see cref="RepositoryCodec.Names"/> without importing, as <c>RepositoryCheck</c> decodes), so a
    /// reference to a CARRIED class decodes as the interface-typed reference the binder made, a fact of
    /// the class table that no description in the record states.</summary>
    private static DecodedRecord DecodeInOwnScope(BoundCompilation comp, RepositoryRecord record) =>
        RepositoryCodec.Decode(record, RepositoryCodec.Names(record, SessionOf(comp).OoClasses, [], import: false));

    /// <summary>§2023:6.3's invariant for one signature (a unit's or a method's): each decoded formal and the decoded returning
    /// item are indistinguishable from the bound ones.</summary>
    private static void RoundTrip(string at, IReadOnlyList<(DataItem Item, int Position, bool ByValue, bool Optional)> formals, DataItem? returning,
        IReadOnlyList<LinkageFormal> decodedFormals, DataItem? decodedReturning)
    {
        Assert.Equal(formals.Count, decodedFormals.Count);
        for (int i = 0; i < formals.Count; i++)
        {
            Assert.Equal(formals[i].ByValue, decodedFormals[i].ByValue);
            Assert.Equal(formals[i].Optional, decodedFormals[i].Optional);
            Assert.Equal(formals[i].Position, decodedFormals[i].Position);
            Same(at, formals[i].Item, decodedFormals[i].Item);
        }
        Assert.Equal(returning is null, decodedReturning is null);
        if (returning is not null) Same(at, returning, decodedReturning!);
    }

    private static void Same(string unit, DataItem x, DataItem y)
    {
        string at = $"{unit} {x.CobolName}";
        Assert.True(OoConformance.SignatureDifference(x, y, "original", "decoded", EditionInfo.Latest) is null,
            $"{at}: {OoConformance.SignatureDifference(x, y, "original", "decoded", EditionInfo.Latest)}");
        Assert.True(OoConformance.SignatureDifference(y, x, "decoded", "original", EditionInfo.Latest) is null,
            $"{at}: {OoConformance.SignatureDifference(y, x, "decoded", "original", EditionInfo.Latest)}");
        Assert.True(StrongTypeModel.SameElementaryLayout(x, y, EditionInfo.Latest), $"{at}: SameElementaryLayout");
        // A signature item is a level 1 item, so its type is the one its own TYPE clause names. The subject of a PROPERTY clause may
        // stand in a typed group, but the accessor's item has only "the data description of the subject of the entry" (§2023:13.18.42.4 GR1):
        // the group's type is not in it, and the decoded item, which has no group, is of no type.
        bool ownType = ReferenceEquals(StrongTypeModel.TypeAnchor(x), x);
        Assert.True((ownType && StrongTypeModel.SameType(x, x, EditionInfo.Latest)) == StrongTypeModel.SameType(x, y, EditionInfo.Latest), $"{at}: SameType");
        Assert.True(x.ImageWidth == y.ImageWidth, $"{at}: ImageWidth {x.ImageWidth} vs {y.ImageWidth}");
        Assert.True(x.ByteWidth == y.ByteWidth, $"{at}: ByteWidth {x.ByteWidth} vs {y.ByteWidth}");
        Assert.True(BitLayout.ExtentBits(x) == BitLayout.ExtentBits(y), $"{at}: ExtentBits");
        Assert.True(HostSurface.TypeOf(x) == HostSurface.TypeOf(y), $"{at}: host type {HostSurface.TypeOf(x)} vs {HostSurface.TypeOf(y)}");
        var xs = RecordTree.DescendantsOf(x).Prepend(x).ToList();
        var ys = RecordTree.DescendantsOf(y).Prepend(y).ToList();
        Assert.True(xs.Count == ys.Count, $"{at}: {xs.Count} entries vs {ys.Count}");
        for (int i = 0; i < xs.Count; i++)
        {
            SameEntry($"{at} / {xs[i].CobolName}", xs[i], ys[i]);
            // The links between entries are positions in the tree (an object outside it is -1 on both sides).
            Assert.True(Link(xs, xs[i].OccursSpec?.Depending) == Link(ys, ys[i].OccursSpec?.Depending),
                $"{at} / {xs[i].CobolName}: DEPENDING ON entry {Link(xs, xs[i].OccursSpec?.Depending)} vs {Link(ys, ys[i].OccursSpec?.Depending)}");
            Assert.True(Link(xs, xs[i].RedefinesTarget) == Link(ys, ys[i].RedefinesTarget),
                $"{at} / {xs[i].CobolName}: REDEFINES entry {Link(xs, xs[i].RedefinesTarget)} vs {Link(ys, ys[i].RedefinesTarget)}");
        }
    }

    private static int Link(List<DataItem> entries, DataItem? target) =>
        target is null ? -1 : entries.FindIndex(e => ReferenceEquals(e, target));

    /// <summary>§2023:6.3's normalization of <c>PicInfo</c>: record equality with the four restriction members and the editing
    /// rules set aside, the rules element-wise, the restriction names equal as written (one scope), and the restrictions
    /// equal by their relations.</summary>
    private static void SameEntry(string at, DataItem x, DataItem y)
    {
        Assert.True(x.Level == y.Level && x.CobolName == y.CobolName && x.Occurs == y.Occurs, $"{at}: level, name or OCCURS");
        Assert.True(x.IsGroup == y.IsGroup && x.IsAsIfElementary == y.IsAsIfElementary, $"{at}: group shape");
        if (x.Pic is not { } p || y.Pic is not { } q)
        {
            Assert.True(x.Pic is null && y.Pic is null, $"{at}: PICTURE presence");
            return;
        }
        Assert.True((p with { EditingRules = null, RestrictedTypeName = null, RestrictedTypeDecl = null, RestrictedPrototypeName = null })
            == (q with { EditingRules = null, RestrictedTypeName = null, RestrictedTypeDecl = null, RestrictedPrototypeName = null }),
            $"{at}: PicInfo {p} vs {q}");
        Assert.True(p.EditingRules is null ? q.EditingRules is null : q.EditingRules is { } qr && p.EditingRules.SequenceEqual(qr), $"{at}: EditingRules");
        Assert.True(p.RestrictedTypeName == q.RestrictedTypeName && p.RestrictedPrototypeName == q.RestrictedPrototypeName, $"{at}: restriction names");
        if (p.RestrictedTypeName is not null)
            Assert.True(StrongTypeModel.SameRestriction(StrongTypeModel.PointerRestriction(x), StrongTypeModel.PointerRestriction(y), EditionInfo.Latest), $"{at}: SameRestriction");
        if (p.RestrictedPrototypeName is not null)
        {
            // The USAGE clause's TO phrase, which §2023:8.5.3.1 and the identity rules compare.
            Assert.True(PointerRestrictions.NamedRestriction(x) == PointerRestrictions.NamedRestriction(y),
                $"{at}: NamedRestriction {PointerRestrictions.NamedRestriction(x)} vs {PointerRestrictions.NamedRestriction(y)}");
            Assert.True(x.PointerRestrictionIdentity == y.PointerRestrictionIdentity,
                $"{at}: restriction identity {x.PointerRestrictionIdentity} vs {y.PointerRestrictionIdentity}");
            Assert.True(PrototypeSignatures.Same(x.RestrictedPrototype!.Signature, y.RestrictedPrototype!.Signature), $"{at}: referenced prototype signature");
        }
    }

    internal static BoundCompilation Bind(string source, int edition, bool permissive = false, bool repositoryUpdate = true)
    {
        string path = Path.Combine(Path.GetTempPath(), $"repocodec_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try { return BindFile(path, edition, TestSourceFormat.Inline, permissive, repositoryUpdate); }
        finally { FileHarness.TryDelete(path); }
    }

    internal static BoundCompilation BindFile(string path, int edition, InitialReferenceFormat format, bool permissive = false,
        bool repositoryUpdate = true, bool conformanceChecking = true, string? repositoryDirectory = null) =>
        BindFile(path, EditionInfo.Of(edition, permissive), format, repositoryUpdate, conformanceChecking, repositoryDirectory);

    internal static BoundCompilation BindFile(string path, EditionInfo target, InitialReferenceFormat format,
        bool repositoryUpdate = true, bool conformanceChecking = true, string? repositoryDirectory = null)
    {
        var diags = new DiagnosticBag();
        var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = format, Edition = target,
            CopySearchPaths = [Path.GetDirectoryName(path)!] });   // the suite's library: the case's own directory
        var parsed = frontend.Parse(path, diags);
        var tree = parsed.Tree;
        Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
        var context = new EditionContext(target) { RepositoryUpdate = repositoryUpdate, ConformanceChecking = conformanceChecking };
        var driver = new CompilationGroupBinder();
        // the external repository a class of another group is imported from (DESIGN-external-repository §9.3), searched as the driver searches --repository DIR
        var repository = repositoryDirectory is null ? null
            : RepositorySearchSpace.None with { Directories = [repositoryDirectory], DirectoriesNamed = true, Inputs = new CompilationInputs() };
        var comp = driver.Bind(tree!, context, parsed.Directives, repository);
        Assert.False(context.HasErrors, string.Join("\n", context.Diagnostics));
        Sessions.Add(comp, driver.Session);
        return comp;
    }

    /// <summary>The binder-side half of each bind this helper made, keyed by its compilation: the encoder reads a source element's
    /// data binder (<see cref="RepositoryCodec.Of(BoundUnit, DataBinder)"/>), which the bound compilation a backend reads does not
    /// carry.</summary>
    private static readonly ConditionalWeakTable<BoundCompilation, BindSession> Sessions = new();

    private static BindSession SessionOf(BoundCompilation comp) =>
        Sessions.TryGetValue(comp, out var session) ? session
            : throw new InvalidOperationException("the compilation was not bound by RepositoryCodecTests.BindFile");

    private static ElementBinders BindersOf(BoundCompilation comp) => SessionOf(comp).Binders;

    /// <summary>The record the encoder writes for <paramref name="unit"/> of <paramref name="comp"/>.</summary>
    internal static RepositoryRecord RecordOf(BoundCompilation comp, BoundUnit unit) => RepositoryCodec.Of(unit, BindersOf(comp).Of(unit).Data);

    /// <summary>The record the encoder writes for the class <paramref name="cls"/> of <paramref name="comp"/>.</summary>
    internal static RepositoryRecord RecordOf(BoundCompilation comp, OoClassUnit cls) => RepositoryCodec.Of(cls, BindersOf(comp).ObjectOf(cls).Data);

    /// <summary>The record the encoder writes for the interface <paramref name="iface"/> of <paramref name="comp"/>.</summary>
    internal static RepositoryRecord RecordOf(BoundCompilation comp, OoInterfaceSymbol iface) =>
        RepositoryCodec.Of(iface, BindersOf(comp).Interfaces[iface]);
}
