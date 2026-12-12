      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4770-foreign-run-ended-by-section-in-an-entry
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4770.  VALEU is no clause of a data description entry and the section header MAIN SECTION ends the run it
      *> opens: the run is named (COBOL1941 at VALEU), not left to the generic report at SECTION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4770A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9 VALEU MAIN SECTION.
       01 C PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4845-foreign-run-ended-by-a-keyword-header-in-an-entry
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4845.  VALEU is no clause of a data description entry and the LINKAGE of LINKAGE SECTION ends the run it
      *> opens: the run is named (COBOL1941 at VALEU), as when MAIN SECTION ends it (PB4770).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4845A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9 VALEU
       LINKAGE SECTION.
       01 C PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb917_clause_lists_repeat_where_printed
      *> rules: [FMT-13.16.2, 1985-FMT-VI.5.11.2]
      *> accept: [85]
      *>---
      *> kb/Work PB917 - the positive twin of the pb917-* negatives (compile-only).  ISO 5.2.7 licenses repetition only where an ellipsis stands, and 12.4.5.1 prints one:
      *> `ALTERNATE RECORD KEY IS ... [ WITH DUPLICATES ] ...` repeats, so TWO ALTERNATE RECORD KEY clauses on one file control entry are legal; every other clause appears once.
      *> The clauses of a file control entry (12.4.5.2 SR1) and of a data description entry may be written in any order, each once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB917REPEATOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "W13PPB917REPEATOK.dat"
               ORGANIZATION IS INDEXED
               ALTERNATE RECORD KEY IS GA WITH DUPLICATES
               RECORD KEY IS GK
               ALTERNATE RECORD KEY IS GB WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  G BLOCK CONTAINS 2 RECORDS.
       01  GR.
           05  GK PIC X.
           05  GA PIC X.
           05  GB PIC X.
       WORKING-STORAGE SECTION.
       01  N VALUE 12 USAGE DISPLAY PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM W13PPB917REPEATOK.
      *>--- test
      *> id: pb917-data-usage-twice
      *> rules: [FMT-13.16.2, FMT-13.18.52.2]
      *> portable: unverified
      *>---
      *> kb/Work PB917 - ISO 5.2.6.2 (cite.py OK): brackets "indicate that the syntax element contained within the brackets ... may be explicitly specified or that portion of the
      *> general format may be omitted"; 5.2.7 (cite.py OK): "the ellipsis represents the position at which the user elects repetition of a portion of a format".  13.16.2 Format 1
      *> prints [ usage-clause ] once with no ellipsis, so USAGE written twice is non-conforming (the last USAGE used to win silently).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB917USAGETWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N USAGE DISPLAY USAGE BINARY PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO N.
           DISPLAY N.
           STOP RUN.
      *>--- test
      *> id: pb501_condition_name_entry_format
      *> rules: [GR-13.16.4-3, 1985-GR-IV.4.2.2.1.1.1-p1]
      *> accept: [85]
      *>---
      *> ISO 13.16.2 format 3 - `88 condition-name-1 value-clause .` - the OVER-REJECTION guard for the entry-format
      *> screen that enforces it (kb/Work PB501). Format 3 requires BOTH constituents, and the screen has to accept
      *> every legal spelling of the pair while refusing an entry that is missing either one. The shapes below are
      *> the ones the screen could have mis-read:
      *>   N-SEVEN  - the plain single-literal form.
      *>   N-RANGE  - the THROUGH range form (13.18.63.2 format 3's second brace pair with the THRU bracket).
      *>   N-LIST   - several literal items, which the ellipsis in that figure admits.
      *>   G-88     - a condition-name over a GROUP conditional variable (8.8.4.2.1 treats an alphanumeric group
      *>              item as an elementary alphanumeric data item), which carries no PICTURE of its own.
      *> Expected values are derived from 13.16.4 GR3 - a condition-name is true when the conditional variable
      *> holds one of the values associated with it. (The `WHEN SET TO FALSE` bracket is a COBOL-2002 addition and
      *> rides its own introduction gate, so it is not written here: the ENTRY-format rule this case guards does
      *> not differ by edition, and one golden at the introducing edition is what it needs.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB501FORMAT3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 07.
          88 N-SEVEN  VALUE 07.
          88 N-RANGE  VALUE 1 THRU 9.
          88 N-LIST   VALUE 01 03 07.
       01 G.
          05 GA PIC X(2) VALUE "AB".
          88 G-AB  VALUE "AB".
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           IF N-SEVEN DISPLAY "SEVEN=T" ELSE DISPLAY "SEVEN=F" END-IF
           IF N-RANGE DISPLAY "RANGE=T" ELSE DISPLAY "RANGE=F" END-IF
           IF N-LIST  DISPLAY "LIST=T"  ELSE DISPLAY "LIST=F"  END-IF
           IF G-AB    DISPLAY "GAB=T"   ELSE DISPLAY "GAB=F"   END-IF
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           EXIT PROGRAM.
       END PROGRAM PB501FORMAT3.
      *>--- test
      *> id: pb515_index_item_without_value
      *> rules: [SR-13.16.3-10]
      *> accept: [85]
      *>---
      *> ISO/IEC 1989:2023 13.16.3 SR10 (kb/Work PB515) forbids a VALUE clause on a data item of class index;
      *> an index data item takes its value from SET (14.9.39.4 GR1). This is the legal spelling beside the
      *> negative pb515-value-on-index-item, written (77 I) and inherited (13.18.60.4 GR1: 01 G USAGE INDEX makes
      *> A and B two index data items).
      *> WHY EACH LINE CAN FAIL:
      *>   I=       I saved X at 3, so T(X) after SET X TO I is C.
      *>   AB=      A saved X at 1 and B at 5 - two distinct items: A E. One shared cell would print E E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB515IXPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "ABCDE".
           05 T PIC X OCCURS 5 INDEXED BY X.
       77 I USAGE INDEX.
       01 G USAGE INDEX.
           05 A.
           05 B.
       PROCEDURE DIVISION.
       MAIN.
           SET X TO 3
           SET I TO X
           SET X TO 1
           SET A TO X
           SET X TO 5
           SET B TO X
           SET X TO I
           DISPLAY "I=" T (X)
           SET X TO A
           DISPLAY "AB=" T (X) WITH NO ADVANCING
           SET X TO B
           DISPLAY " " T (X)
           EXIT PROGRAM.
       END PROGRAM PB515IXPOS.
      *>--- test
      *> id: w66g-pb1300-composed-based-level
      *> rules: [SR-13.16.3-16, GR-13.18.57.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1300 -- a TYPE clause composes the template's BASED
      *> clause into its subject ("as though the data description
      *> identified by type-name-1 had been coded in place"; BASED is
      *> not in the exclusion list), so a level-05 subject becomes a
      *> level-05 BASED entry, which §2023:13.16.3 SR16 forbids.
      *> cite.py --check 13.18.57.4 "excluding the level-number, name,
      *>   alignment, and the GLOBAL, SELECT WHEN, and TYPEDEF clauses
      *>   specified for type-name-1" -> OK §2023:13.18.57.4 GR1
      *> cite.py --check 13.16.3 "The level number of such data
      *>   description entries shall be 1 or 77" -> OK §2023:13.16.3 SR16
      *> The level-01 twin (01 X TYPE T) is legal and based: see
      *> 2002/w66g_pb1300_type_same_as_composition. Expected:
      *> COBOL2510 (composed-based-placement) on X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W66GNB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF BASED PIC X(5).
       01  G.
           05  X TYPE T.
       PROCEDURE DIVISION.
           DISPLAY "G=[" G "]".
           STOP RUN.
      *>--- test
      *> id: pb5708-any-length-value-2014
      *> rules: [SR-13.16.3-17]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> §2014:13.16.2 SR17: "If the ANY LENGTH clause is specified, the
      *> only other clauses permitted are level-number, entry-name,
      *> PICTURE, USAGE, and VALUE" (§2023:13.16.3 SR17 the same), so L1
      *> conforms from 2014; COBOL-2002 lists no VALUE (§2002:13.14.2
      *> SR16) and refuses it (g2-any-length-value-refused).
      *> §2014:13.18.63.3 GR3: "In the linkage section, VALUE clauses
      *> take effect only during the execution of an explicit or
      *> implicit INITIALIZE statement", so L1 is first the argument
      *> "XYZ", then after INITIALIZE ... ALL TO VALUE it holds "A"
      *> padded with spaces to the argument's length: "A  ". L1 is WA,
      *> passed by reference, so WA then reads "A  " as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5708A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           CALL "PB5708B" USING WA
           DISPLAY "WA=[" WA "]"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5708B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC X ANY LENGTH VALUE "A".
       PROCEDURE DIVISION USING L1.
           DISPLAY "L1=[" L1 "]"
           INITIALIZE L1 ALL TO VALUE
           DISPLAY "L1=[" L1 "]"
           GOBACK.
       END PROGRAM PB5708B.
       END PROGRAM PB5708A.
      *>--- test
      *> id: l1-present-when-level-01
      *> rules: [SR-13.16.3-20]
      *> portable: unverified
      *>---
      *> ISO §2023:13.16.3 SR20 data description entry — "The PRESENT WHEN
      *> clause shall not be specified in a data description entry that
      *> has a level number of 1 or 77."
      *>   python scripts/spec/cite.py --check 13.16.3 "The PRESENT
      *>   WHEN clause shall not be specified in a data description
      *>   entry that has a level number of 1 or 77."
      *>   -> OK  §2023:13.16.3 SR20  (Syntax rules)
      *>
      *> ⛔ THIS FIXTURE WRITES THE RULE'S OWN FORBIDDEN CONSTRUCT — a
      *> LEVEL 1 entry carrying PRESENT WHEN — and that is the whole
      *> point of it. The pre-existing witness
      *> negative/declined-validate-present-when.cob writes
      *> `05 WS-A PIC X(4) PRESENT WHEN WS-F = 1.`, a level SR20
      *> PERMITS; it pins the Annex A.4.14 decline, never SR20's
      *> prohibition. Its twin for level 77 is
      *> negative/l1-present-when-level-77.cob.
      *>
      *> WHY THE ROW IS CONFORMS AND WHY A NEGATIVE IS ITS WITNESS.
      *> §2023:13.16.2 Format 1's `[ validation-clauses ]` group is the only
      *> place a data description entry can carry PRESENT WHEN, and
      *> that clause (§2023:13.18.41 format 2) is item 5 of Annex A.4.14
      *> (VALIDATE), an optional element whose support this
      *> implementation does not claim (docs/CONFORMANCE.md §5). Annex
      *> A.4.1 admits the syntax of an optional element only when
      *> support is claimed, so the clause is refused BY NAME with
      *> COBOL1708 in EVERY data description entry — level 1 and 77
      *> included. The antecedent SR20 forbids can therefore never be
      *> constructed and the prohibition cannot be violated: kb/Work
      *> PB371's landed vacuously-satisfied CONFORMS shape.
      *>
      *> ⛔ AND IT STOPS PASSING THE DAY THE ROW NEEDS RE-ADJUDICATING.
      *> kb/Work PB283 (the A.4.14 posture) is OPEN. If VALIDATE is
      *> ever claimed, the clause is admitted and this level-1 entry
      *> must then be diagnosed on SR20's own ground rather than by the
      *> decline; COBOL1708 stops being the answer and this fixture
      *> goes red — which is exactly what PB371 requires of a vacuity
      *> witness and exactly what the level-05 fixture cannot do.
      *>
      *> EDITIONS. The validation-clauses group enters at COBOL-2002
      *> (grammar arm `{is2002()}? validationClause`), so at --std 85
      *> the same source is an ordinary syntax error rather than this
      *> decline and the rule has no 85 leg; the reject-at header names
      *> 2002, 2014 and 2023 only.
      *>
      *> POSITIVE CONTROL, WHICH MUST KEEP COMPILING:
      *> conformance-suite/cases/_unassigned/declined_rw_present_varying_control.cob
      *> — report-writer PRESENT WHEN (§2023:13.18.41 format 1, Annex A.4.11
      *> item 14) is a DIFFERENT clause with the same spelling, it IS
      *> supported, and SR20 does not govern it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PW01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC 9.
       01 WS-A PIC X(4) PRESENT WHEN WS-F = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "UNREACHABLE".
           STOP RUN.
      *>--- test
      *> id: l1-present-when-level-77
      *> rules: [SR-13.16.3-20]
      *> portable: unverified
      *>---
      *> ISO §2023:13.16.3 SR20 data description entry — "The PRESENT WHEN
      *> clause shall not be specified in a data description entry that
      *> has a level number of 1 or 77."
      *>   python scripts/spec/cite.py --check 13.16.3 "The PRESENT
      *>   WHEN clause shall not be specified in a data description
      *>   entry that has a level number of 1 or 77."
      *>   -> OK  §2023:13.16.3 SR20  (Syntax rules)
      *>
      *> ⛔ THE LEVEL 77 HALF. SR20 names TWO level numbers and they are
      *> not the same construct: level 1 is a record description entry,
      *> 77 is a noncontiguous elementary item (§2023:13.16.3 SR1 admits
      *> "77 or 1 through 49", SR2 requires the data-name format of the
      *> entry-name clause at 77). A witness that wrote only one of the
      *> two would leave the other spelling unpinned, so each has its
      *> own fixture; the level-1 twin is
      *> negative/l1-present-when-level-01.cob.
      *>
      *> WHY THE ROW IS CONFORMS AND WHY A NEGATIVE IS ITS WITNESS.
      *> §2023:13.16.2 Format 1's `[ validation-clauses ]` group is the only
      *> place a data description entry can carry PRESENT WHEN, and
      *> that clause (§2023:13.18.41 format 2) is item 5 of Annex A.4.14
      *> (VALIDATE), an optional element whose support this
      *> implementation does not claim (docs/CONFORMANCE.md §5). Annex
      *> A.4.1 admits the syntax of an optional element only when
      *> support is claimed, so the clause is refused BY NAME with
      *> COBOL1708 in EVERY data description entry — 77 included.
      *> The antecedent SR20 forbids can therefore never be constructed
      *> and the prohibition cannot be violated: kb/Work PB371's landed
      *> vacuously-satisfied CONFORMS shape.
      *>
      *> ⛔ AND IT STOPS PASSING THE DAY THE ROW NEEDS RE-ADJUDICATING.
      *> kb/Work PB283 (the A.4.14 posture) is OPEN. If VALIDATE is
      *> ever claimed, the clause is admitted and this 77 entry must
      *> then be diagnosed on SR20's own ground rather than by the
      *> decline; COBOL1708 stops being the answer and this fixture
      *> goes red.
      *>
      *> EDITIONS. The validation-clauses group enters at COBOL-2002
      *> (grammar arm `{is2002()}? validationClause`), so at --std 85
      *> the same source is an ordinary syntax error rather than this
      *> decline and the rule has no 85 leg; the reject-at header names
      *> 2002, 2014 and 2023 only.
      *>
      *> POSITIVE CONTROL, WHICH MUST KEEP COMPILING:
      *> conformance-suite/cases/_unassigned/declined_rw_present_varying_control.cob
      *> — report-writer PRESENT WHEN (§2023:13.18.41 format 1, Annex A.4.11
      *> item 14) is a DIFFERENT clause with the same spelling, it IS
      *> supported, and SR20 does not govern it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PW77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F PIC 9.
       77 WS-A PIC X(4) PRESENT WHEN WS-F = 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "UNREACHABLE".
           STOP RUN.
      *>--- test
      *> id: l1_renames_through_thru
      *> rules: [SR-13.16.3-22, SR-13.18.45.3-1, SR-13.18.45.3-9, FMT-13.18.45.2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO §2023:13.16.3 SR22 data description entry, FORMAT 2 (renames) —
      *> "The words THROUGH and THRU are equivalent."
      *>   python scripts/spec/cite.py --check 13.16.3 "The words
      *>   THROUGH and THRU are equivalent."
      *>   -> OK  §2023:13.16.3 SR22  (Syntax rules)
      *>
      *> SCOPE — WHICH FORMAT THE RULE GOVERNS. SR22 stands under the
      *> "FORMAT 2" heading of §2023:13.16.3; the "FORMATS 3 AND 4" heading
      *> comes AFTER it and opens SR23. So the rule is about the
      *> §2023:13.16.2 Format 2 (renames) entry
      *>   66 data-name-1 RENAMES data-name-4 [{THROUGH|THRU}
      *>   data-name-5] .
      *> — not the level-88 VALUE ... THRU of formats 3 and 4.
      *>
      *> DERIVATION. Equivalence means the two spellings select the
      *> same alternative of that brace, so both 66 entries are the
      *> same clause and §2023:13.18.45.4 GR2 gives each the SAME area:
      *>   python scripts/spec/cite.py --check 13.18.45.4 "When the
      *>   THROUGH phrase is specified, data-name-1 defines an
      *>   alphanumeric group item that includes all elementary items
      *>   starting with data-name-2"
      *>   -> OK  §2023:13.18.45.4 GR2  (General rules)
      *> "...an alphanumeric group item that includes all elementary
      *> items starting with data-name-2 ... and concluding with
      *> data-name-3". WS-A holds AB, WS-B holds CD, WS-C holds EF, so
      *> three consequences follow and each is displayed:
      *>   1. R1=[ABCD] and R2=[ABCD] — both areas start at WS-A and
      *>      conclude with WS-B, so both read the same four bytes;
      *>   2. R1=[WXYZ] after MOVE "WXYZ" TO WS-R2 — one storage area,
      *>      so a write through the THROUGH-spelled name is read back
      *>      through the THRU-spelled one;
      *>   3. C=[EF] — the area CONCLUDES with WS-B for both spellings;
      *>      neither reaches into WS-C.
      *> The legs are distinguishable: a compiler that accepted only
      *> THRU would reject the WS-R2 entry outright; one that treated
      *> THROUGH as a different (say, single-item) rename would print
      *> R2=[AB] on line 2 or leave R1 unchanged on line 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RNTHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-A PIC X(2).
          05 WS-B PIC X(2).
          05 WS-C PIC X(2).
       66 WS-R1 RENAMES WS-A THRU WS-B.
       66 WS-R2 RENAMES WS-A THROUGH WS-B.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO WS-A.
           MOVE "CD" TO WS-B.
           MOVE "EF" TO WS-C.
           DISPLAY "R1=[" WS-R1 "]".
           DISPLAY "R2=[" WS-R2 "]".
           MOVE "WXYZ" TO WS-R2.
           DISPLAY "R1=[" WS-R1 "]".
           DISPLAY "C=[" WS-C "]".
           EXIT PROGRAM.
       END PROGRAM L1RNTHR.
      *>--- test
      *> id: pb488-cond-var-class-index
      *> rules: [SR-13.16.3-24, SR-13.18.60.3-11]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 13.16.3 syntax rule 24 - "... e) A data item of the class index, message-tag, object, or
      *> pointer", and the same prohibition at 13.18.60.3 syntax rule 11 - "An elementary data item of class index,
      *> message-tag, object, or pointer shall not be a conditional variable."
      *>
      *> kb/Work PB488: the compiler had IMPLEMENTED this. `SET IX TO 1` then `IF IX-ONE` took the TRUE branch at
      *> all four editions - a working nonconforming feature, which is the under-rejection users come to depend on.
      *> Class index exists in COBOL-85 and the 85 exclusion list names "an index data item", so all four reject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-CLASS-INDEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       88 IX-ONE VALUE 1.
       PROCEDURE DIVISION.
           SET IX TO 1
           IF IX-ONE DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
