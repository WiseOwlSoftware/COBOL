*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb485_entry_format_legal_forms
*> rules: [SR-13.16.3-1, SR-13.16.3-2, GR-13.18.33.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 13.16.2 formats 1-3 and 13.18.33.4 GR2 -- the OVER-REJECTION
      *> GUARD for the COBOL1747 format screen: every legal shape of
      *> each special level-number must still compile.
      *> A 66 RENAMES entry (format 2); the three condition-name spellings
      *> of format 3 -- a single literal, a VALUES ARE list with THRU, and
      *> the WHEN SET TO FALSE tail; and a NAMED 77 noncontiguous item,
      *> which 13.16.3 SR2 requires to carry the data-name format of the
      *> entry-name clause. The WHEN SET TO FALSE entry is DECLARED
      *> and TESTED, not SET: SET condition-name TO FALSE is a
      *> separately-deferred runtime feature, and this golden is about
      *> the ENTRY FORMAT the declaration is written in.
      *> The fourth shape -- a format-1 entry whose ONLY clause is a VALUE
      *> clause, legal under 13.16.3 SR9 -- is the probe that flips the
      *> axis these hold fixed, and it lives in the PENDING sibling
      *> pb485_value_only_format1.cob because SR9's implied PICTURE is not
      *> implemented yet. The screen is safe from it by CONSTRUCTION: the
      *> level-number selects which format check runs and the body only
      *> answers it, never the reverse, so a level-01 entry is never
      *> tested against the format-3 shape at all. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485P3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
       66  R RENAMES A THRU B.
       77  N PIC 9 VALUE 3.
       88  N-IS-THREE VALUE 3.
       88  N-IN-RANGE VALUES ARE 1 THRU 5.
       88  N-TOGGLE VALUE 3 WHEN SET TO FALSE 0.
       PROCEDURE DIVISION.
           DISPLAY R
           IF N-IS-THREE DISPLAY "THREE" END-IF
           IF N-IN-RANGE DISPLAY "RANGE" END-IF
           IF N-TOGGLE DISPLAY "TOGGLE" END-IF
           DISPLAY N
           GOBACK.
END PROGRAM PB485P3.
*>--- test
*> id: pb485-level-78-working-storage
*> rules: [SR-13.16.3-1, SR-13.18.33.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.33.3 SR5: "Data description entries in the
      *> working-storage section, local-storage section, and linkage
      *> section shall have level-numbers 66, 77, 88, or 1 through 49."
      *> 78 is the MicroFocus/GnuCOBOL constant extension; ISO defines no
      *> such level and the conforming spelling is the 13.10 CONSTANT
      *> entry (see conformance/2023/pb485_constant_entry_spelling.cob).
      *> REJECTS AT EVERY EDITION: the SR5 set is identical in 1985, 2002,
      *> 2014 and 2023, so this is not an edition gate, and --permissive
      *> has no arm for it (that mode softens REMOVED constructs only).
      *> Before the screen this bound as a memberless GROUP nested under V
      *> -- 78 exceeds every open level -- compiled clean in the strict
      *> 2023 lane and threw NotImplementedCobolFeatureException at RUN
      *> time on the ref-mod below. 4.2.2 requires the compile-time
      *> indication. kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(20) VALUE SPACES.
       78  K VALUE 5.
       PROCEDURE DIVISION.
           MOVE "AB" TO V (K:2)
           DISPLAY V
           STOP RUN.
*>--- test
*> id: pb3682-typedef-usage-index-with-value
*> rules: [SR-13.16.3-10]
*> portable: unverified
*>---
      *> kb/Work PB3682 - ISO 13.16.3 SR10: "The VALUE clause shall not be specified for data items of class index, message-tag, object, or
      *> pointer" (cite.py: OK  13.16.3 10)). The member takes USAGE INDEX from its TYPEDEF group (13.18.60.4 GR1), so its VALUE
      *> is refused in the declaration as it is in storage (COBOL2168).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF USAGE INDEX.
          05 A VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb515-value-on-index-item
*> rules: [SR-13.16.3-10]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 SR10 - "The VALUE clause shall not be specified for data items of class index,
*> message-tag, object, or pointer" - and 8.5.2.1 Table 2 files category index (USAGE INDEX) under class
*> index. 13.18.63.3 SR9 names four usages and not INDEX, and the screen was written from SR9 alone, so this
*> compiled clean at every edition, and the note measured the seeded value live at its pin (kb/Work PB515).
*> The inherited spelling (01 G USAGE INDEX. 05 A VALUE 1.) is the same class by 13.18.60.4 GR1 and draws the
*> same diagnostic - ValueClauseScreenTests pins it. (COBOL2168)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB515IDXVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
77 I USAGE INDEX VALUE 7.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK"
    STOP RUN.
*>--- test
*> id: pb557-value-null-on-pointer
*> rules: [SR-13.16.3-10, SR-13.18.63.3-9]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 SR10 - "The VALUE clause shall not be specified for data items of class index,
*> message-tag, object, or pointer" - and 8.5.2.1 Table 2 files category data-pointer (USAGE POINTER) under
*> class pointer. (13.18.63.3 SR9 restates the rule for four usages and does not name POINTER; SR10 does, by
*> class - kb/Work PB515.) NULL is no escape: 8.4.3.10.1 makes it "a predefined address of class pointer or a
*> predefined content of class message-tag", an identifier under 8.4.3, not a literal.
*> Nothing is lost by the prohibition: 13.18.63.4 GR4 - "data items of class message-tag, class object, and
*> class pointer are initialized to null" - already gives the item this value with no clause written, which
*> conformance-suite/cases/13.18.63-VALUE/pb557_pointer_class_initial_value_is_null pins. (COBOL2168)
*> MEASURED BEFORE: rc=70 with no COBOL diagnostic at all - the raw literal text reached the record-struct
*> initializer and Roslyn reported `CS0029: Cannot implicitly convert type 'string' to
*> 'WiseOwl.Cobol.Runtime.ManagedPointer'`, naming a generated .g.cs file.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB557PTRNULL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE POINTER VALUE NULL.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK"
    STOP RUN.
*>--- test
*> id: pb557-value-on-object-reference
*> rules: [SR-13.16.3-10, SR-13.18.63.3-9]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR9 - "The VALUE clause shall not be specified if a USAGE clause with a phrase of
*> FUNCTION-POINTER, MESSAGE-TAG, OBJECT-REFERENCE, or PROGRAM-POINTER is also specified." (COBOL2168)
*> The screen used to cover TWO of those four usages - the two that already had a diagnostic band - so this
*> program, whose only nonconformance is the VALUE clause, was ACCEPTED.
*> MEASURED BEFORE: rc=0, the program printed OK and the literal was silently discarded. Written with a quoted
*> literal on purpose: `VALUE NULL` on the same entry failed the Roslyn compilation instead (CS0029, 'string'
*> to CobolObject), so a fixture using NULL would have pinned a backend crash and left the SILENT half - the
*> one a user never sees - untested.
*> Rejected from 2002 rather than 85 because USAGE OBJECT REFERENCE is itself post-85; at 85 the entry draws
*> the edition band (COBOL0900) instead, which is a different rule.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB557OBJVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE VALUE "X".
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK"
    STOP RUN.
*>--- test
*> id: pb512-justified-on-a-group
*> rules: [SR-13.16.3-11, SR-13.18.32.3-1]
*> portable: unverified
*>---
      *> ISO 13.16.3 SR11: "The PICTURE, JUSTIFIED, and BLANK WHEN ZERO clauses may be specified only for an
      *> elementary data item." G has a subordinate entry, so it is not elementary (8.5.1.3.1). Before the
      *> clause-placement screen the clause was accepted and INERT - the MOVE below stored 'ab   ', neither the
      *> right-justified value the clause names nor a diagnostic (kb/Work PB512). 85-era; all four editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB512JOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G JUSTIFIED RIGHT.
           05  A PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ab" TO G
           DISPLAY "G=[" G "]"
           STOP RUN.
*>--- test
*> id: pb527-picture-on-a-group
*> rules: [SR-13.16.3-11, SR-13.18.40.3-1]
*> portable: unverified
*>---
      *> ISO 13.18.40.3 SR1, ALL FORMATS: "The PICTURE clause may be specified only at the elementary level."
      *> 8.5.1.3.1 says which entries those are: "The most basic subdivisions of a record, that is, those not
      *> further subdivided, are called elementary items". G is further subdivided, so it is not elementary and
      *> the PICTURE clause on it is illegal source. No edition relaxes the rule - it is 85-era and reads
      *> identically in all four, which is why this fixture rejects at all four.
      *> The shape had NO enforcement site anywhere (kb/Work PB527) and no representation in the bound model
      *> either: DataItem.IsElementary is `Pic is not null` and IsGroup is `Pic is null and Children.Count > 0`,
      *> so an entry with both is NEITHER. Measured before the screen landed: this program compiled clean at
      *> every edition, dropped A from the emitted record struct, and the DISPLAY below crashed the BACKEND with
      *> `error CS1061: 'string' does not contain a definition for 'A'` and a path to a generated .g.cs file -
      *> an internal failure shown to the user in place of a COBOL diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB527NEGGROUPPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G  PIC X(3).
           05  A  PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "QRS" TO G
           DISPLAY A
           STOP RUN.
*>--- test
*> id: pb4638-typedef-same-as-group-one-refusal
*> rules: [SR-13.16.3-12]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.16.3 SR12: "The SAME AS clause shall not be specified in the same data description
      *> entry with any clauses except CONSTANT RECORD, entry-name, EXTERNAL, GLOBAL, level-number, and OCCURS."
      *> TYPEDEF is not among them, so entry T has exactly ONE defect: COBOL1555.
      *> The recovery keeps the SAME AS reference and the TYPEDEF role (kb/Work PB4602), and the type declaration
      *> is then described by Z as a legal entry would be (13.18.49.4 GR1: "as though the data description
      *> identified by data-name-1 had been coded in place of the SAME AS clause").  Y TYPE T therefore has the
      *> subordinate ZA (13.18.57.4 GR2) and the qualified references to it draw nothing (kb/Work PB4638): the former
      *> recovery expanded the declaration's members but never its own SAME AS, so each ZA OF Y drew a false COBOL1639
      *> ("does not uniquely identify a data item").  The one-diagnostic count is pinned by
      *> ReferenceCompositionRecoveryTests.SameAsGroupWithTypedef_SubordinatesOfTheTypeResolve.
      *> reject-at omits 85 because SAME AS and TYPE are COBOL-2002 introductions there (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4638TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z.
          05 ZA PIC X.
          05 ZB PIC 9.
       01 T TYPEDEF SAME AS Z.
       01 Y TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO ZA OF Y
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb487-aligned-co-clause-rules
*> rules: [SR-13.16.3-12, SR-13.16.3-18, SR-13.18.1.3-1]
*> portable: unverified
*>---
      *> kb/Work PB487 - the 13.16.3 PERMITTED-SET rules, which were unenforceable while ALIGNED had no grammar
      *> rule and the vendor catch-all swallowed the word.
      *> SR18: "If a DYNAMIC LENGTH clause is specified, the only other clauses permitted are level-number,
      *> entry-name, PICTURE, USAGE, and VALUE."  ALIGNED is not among them, so entry A violates SR18
      *> (COBOL1563) and, separately, 13.18.1.3 SR1 (COBOL1942 - an alphanumeric elementary item is
      *> neither a bit group item nor an elementary bit data item).
      *> SR12: "The SAME AS clause shall not be specified in the same data description entry with any clauses
      *> except CONSTANT RECORD, entry-name, EXTERNAL, GLOBAL, level-number, and OCCURS."  ALIGNED is not among
      *> them either, so entry C violates SR12 (COBOL1555).  The recovery DROPS the refused ALIGNED and keeps
      *> SAME AS (kb/Work PB4602), so SR1 is not asked of C and draws no second diagnostic.
      *> Both rules were `||` chains over whichever decode flags the author remembered - SR12's could not see
      *> ALIGNED, DYNAMIC LENGTH, GROUP-USAGE, PROPERTY, SELECT WHEN or the validation clauses, and SR18's was
      *> short of four more.  They now read ONE clause-presence SET taken from the parse tree, with
      *> DataClauseKindDriftTests asserting every dataDescriptionClause alternative is in it.
      *> Rejected from 2014, not 85/2002: DYNAMIC LENGTH is a COBOL-2014 introduction, so below it this source
      *> is a different program and the introduction gate answers first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB487OC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC X(3).
       01 A DYNAMIC LENGTH PIC X ALIGNED.
       01 C SAME AS Z ALIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
*>--- test
*> id: pb1262-constant-record-subordinate-dynamic-length
*> rules: [SR-13.16.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1262 - SR13 names DYNAMIC LENGTH among the clauses barred from a subordinate entry (the subordinate screen listed five of the eight).
      *>   cite.py --check 13.16.3 "The ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses and validation-clauses" -> OK
      *> COBOL1549 (constant-record-rule). The positive twin is conformance/2002/pb1262_constant_record_fixed_table.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1262N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 X PIC X VALUE "A" DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
*>--- test
*> id: pb1262-constant-record-type-clone-blank-when-zero
*> rules: [SR-13.16.3-13]
*> portable: unverified
*>---
      *> kb/Work PB1262 - SR13 reaches an item a TYPE clause brings into the CONSTANT RECORD (BLANK WHEN ZERO written in the TYPEDEF).
      *>   cite.py --check 13.16.3 "The ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC LENGTH, select-when, SYNCHRONIZED, and TYPEDEF clauses and validation-clauses" -> OK
      *> COBOL1549 (constant-record-rule). The positive twin is conformance/2002/pb1262_constant_record_fixed_table.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1262N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF.
          05 T PIC 9 BLANK WHEN ZERO.
       01 C CONSTANT RECORD.
          05 X TYPE TT.
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
