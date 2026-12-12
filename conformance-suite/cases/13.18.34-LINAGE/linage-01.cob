      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb523_linage_margins_on_the_medium_85
      *> rules: [GR-13.18.34.4-1, GR-13.18.34.4-4, GR-13.18.34.4-5, GR-13.18.34.4-8, GR-14.9.27.4-18, GR-14.9.51.4-26, DOC-A.1-130]
      *> accept: [85, 2002]
      *>---
      *> ⛔ THE LINAGE TOP AND BOTTOM MARGINS ARE LINES OF THE LOGICAL
      *> PAGE, ON THE MEDIUM — the COBOL-85 half of the kb/Work PB523
      *> assertion. §2023:13.18.34's LINAGE clause, its LINES AT TOP / LINES AT
      *> BOTTOM phrases and §2023:14.9.51.4's ADVANCING rules are unchanged
      *> across the 1985, 2002, 2014 and 2023 editions, so the SAME
      *> physical layout is owed at every one; this fixture and its 2023
      *> twin (conformance-suite/cases/13.18.34-LINAGE/pb523_linage_margins_on_the_medium
      *> .cob) bracket the supported range.
      *>
      *> ⛔ WHY THIS TWIN READS CHARACTERS WHERE THE 2023 ONE READS LINES. The
      *> 2023 fixture reads its print files back with ORGANIZATION IS LINE
      *> SEQUENTIAL, so each DISPLAYed index IS a physical line number.
      *> LINE SEQUENTIAL does not exist at COBOL-85 (it is the 2023
      *> ORGANIZATION phrase; this compiler rejects it with COBOL0900
      *> at --std 85), so the medium is read here one CHARACTER at a time
      *> through a record sequential file with a PIC X record — which
      *> observes the same bytes one level lower, counting the line feeds
      *> that end the physical lines (the line end of a LINAGE file is the
      *> host newline, CR LF or LF, so a byte offset would differ by host;
      *> a line number does not).
      *>
      *> THE RULES.
      *>   python scripts/spec/cite.py --check 13.18.34.4 "The logical
      *>   page size is the sum of the values referenced by each phrase
      *>   except the FOOTING phrase"
      *>   -> OK  §2023:13.18.34.4 GR1  (General rules)
      *>   python scripts/spec/cite.py --check 13.18.34.4 "Integer-3 or
      *>   the value of the data item referenced by data-name-3 specifies
      *>   the number of lines in the top margin on the logical page"
      *>   -> OK  §2023:13.18.34.4 GR4  (General rules)
      *>   python scripts/spec/cite.py --check 13.18.34.4 "Integer-4 or
      *>   the value of the data item referenced by data-name-4 specifies
      *>   the number of lines in the bottom margin on the logical page"
      *>   -> OK  §2023:13.18.34.4 GR5  (General rules)
      *>   python scripts/spec/cite.py --check 13.18.34.4 "Each logical
      *>   page is contiguous to the next with no additional spacing
      *>   provided."   -> OK  §2023:13.18.34.4 GR8  (General rules)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "the device is
      *>   repositioned to the first line that may be written on the next
      *>   logical page"   -> OK  §2023:14.9.51.4 GR26  (General rules)
      *>
      *> THE LOGICAL PAGE. LINAGE IS 2 LINES LINES AT TOP 3 LINES AT
      *> BOTTOM 2. GR1 makes the logical page size the sum of every phrase
      *> but FOOTING — 3 + 2 + 2 = 7 lines — and GR8 lays the pages
      *> contiguously, so page 1 is physical lines 1-7 and page 2 begins
      *> at physical line 8. GR4 gives the top margin the first 3 lines of
      *> a page, GR2 the page body the next 2, GR5 the bottom margin the
      *> last 2; page-1 body lines 1-2 are physical lines 4-5 and page-2
      *> body lines 1-2 are physical lines 11-12. GR7 d) puts the device
      *> on body line 1 at OPEN OUTPUT.
      *>
      *> THE THREE WRITES. §2023:14.9.51.4 GR25f presents the line after the
      *> advance and §2023:13.18.34.4 GR7c 2 adds the advance to the counter:
      *>   W1: counter 1 -> 2, AAAA on page-1 body line 2  = line 5.
      *>   W2: the counter would reach 3, past the page size — §2023:14.9.51.4
      *>       GR26 a)'s page overflow — and with the AFTER phrase "the
      *>       device is repositioned to the first line that may be
      *>       written on the next logical page and the logical record is
      *>       presented on that line": page-2 body line 1 = line 11.
      *>       GR7 c) 4 resets the counter to one.
      *>   W3: counter 1 -> 2, CCCC on page-2 body line 2 = line 12.
      *>
      *> THE LINES THAT FOLLOW FROM. Every physical line ends in a line
      *> feed, the last one (line 12) at CLOSE, so the reader sees 12 line
      *> feeds; the first A is on the line after the 4 that ended blank,
      *> the first B after 10 and the first C after 11:
      *> LINES=  12, A@=   5, B@=  11, C@=  12. A compiler that keeps the
      *> margins in the LINAGE-COUNTER but not on the medium writes the 5
      *> margin lines between AAAA and BBBB as ONE, and produces LINES=0004,
      *> A@=0002, B@=0003, C@=0004 — every one of the four values differs,
      *> so no single arithmetic accident can make this fixture pass.
      *>
      *> ⛔ WHY EACH WRITE IS PRECEDED BY ITS OWN MOVE. §2023:14.9.51.4 GR4 —
      *>   python scripts/spec/cite.py --check 14.9.51.4 "The logical
      *>   record released by the successful execution of the WRITE
      *>   statement is no longer available in the record area unless the
      *>   file-name associated with record-name-1 is specified in a SAME
      *>   RECORD AREA clause."   -> OK  §2023:14.9.51.4 GR4  (General rules)
      *> PRTA is not named in a SAME RECORD AREA clause, so the record
      *> area is unavailable after each WRITE and a second WRITE of the
      *> same item would release bytes the standard does not define.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB523L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTA ASSIGN TO "pb523l-a.prt".
           SELECT RDA ASSIGN TO "pb523l-a.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTA LINAGE IS 2 LINES LINES AT TOP 3 LINES AT BOTTOM 2.
       01 A-REC PIC X(4).
       FD RDA.
       01 R-CHAR PIC X.
       WORKING-STORAGE SECTION.
       01 POSN PIC 9(4) VALUE 0.
       01 EOF-SW PIC 9 VALUE 0.
       01 AT-A PIC 9(4) VALUE 0.
       01 AT-B PIC 9(4) VALUE 0.
       01 AT-C PIC 9(4) VALUE 0.
       01  POSN-E PIC ZZZ9.
       01  AT-A-E PIC ZZZ9.
       01  AT-B-E PIC ZZZ9.
       01  AT-C-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRTA.
           MOVE "AAAA" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           MOVE "BBBB" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           MOVE "CCCC" TO A-REC.
           WRITE A-REC AFTER ADVANCING 1 LINE.
           CLOSE PRTA.
           OPEN INPUT RDA.
           PERFORM UNTIL EOF-SW = 1
               READ RDA
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       IF R-CHAR = SYM-X0A
                           ADD 1 TO POSN
                       END-IF
                       IF R-CHAR = "A" AND AT-A = 0
                           COMPUTE AT-A = POSN + 1
                       END-IF
                       IF R-CHAR = "B" AND AT-B = 0
                           COMPUTE AT-B = POSN + 1
                       END-IF
                       IF R-CHAR = "C" AND AT-C = 0
                           COMPUTE AT-C = POSN + 1
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RDA.
           MOVE POSN TO POSN-E
           DISPLAY "LINES=" POSN-E.
           MOVE AT-A TO AT-A-E
           DISPLAY "A@=" AT-A-E.
           MOVE AT-B TO AT-B-E
           DISPLAY "B@=" AT-B-E.
           MOVE AT-C TO AT-C-E
           DISPLAY "C@=" AT-C-E.
           EXIT PROGRAM.
       END PROGRAM PB523L.
      *>--- test
      *> id: pb489_linage_qualified_operands
      *> rules: [GR-13.18.34.4-2, FMT-13.18.34.2]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.18.34.2 — the LINAGE clause's general format prints
      *> data-name-1 … data-name-4, and a data-name in a general format
      *> is a QUALIFIED-DATA-NAME (§2023:8.4.2.2.2 Format 1):
      *>   python scripts/spec/cite.py --check 8.4.2.2.3 "A name may be
      *>   qualified even though it does not need qualification"
      *>   -> OK  §2023:8.4.2.2.3 SR2  (Syntax rules)
      *>   python scripts/spec/cite.py --check 8.4.2.2.3 "For each non
      *>   unique user-defined name that is explicitly referenced,
      *>   uniqueness shall be established through a sequence of
      *>   qualifiers that precludes any ambiguity of reference."
      *>   -> OK  §2023:8.4.2.2.3 SR1  (Syntax rules)
      *> so `LINAGE IS PG-SZ OF R-GRP LINES` is legal — and, in THIS
      *> program, where W-GRP and R-GRP each declare PG-SZ, FT-AT, TP-MG
      *> and BT-MG, the qualified form is the ONLY legal way to name any
      *> of the eight items.
      *>
      *> WHAT THE VALUE IS. §2023:13.18.34.4 GR6:
      *>   python scripts/spec/cite.py --check 13.18.34.4 "If a literal
      *>   is specified, the value is always that literal."
      *>   -> OK  §2023:13.18.34.4 GR6a
      *>   python scripts/spec/cite.py --check 13.18.34.4 "If a data-name
      *>   is specified, the value is the content of the data item
      *>   referenced by the associated data-name"
      *>   -> OK  §2023:13.18.34.4 GR6b
      *> GR6 a) and GR6 b) are two routes to ONE number, so a clause
      *> written with four literals and a clause written with four
      *> qualified data-names HOLDING THOSE LITERALS describe the SAME
      *> logical page. That equivalence is the whole assertion here, and
      *> it is why the fixture writes two files and compares them rather
      *> than restating a page-geometry derivation: PRTL carries
      *> `LINAGE 2 FOOTING 2 TOP 3 BOTTOM 2` as literals, PRTQ carries the
      *> same four values as `… OF R-GRP`, and every observable of the
      *> two files must agree, value for value.
      *>
      *> ⛔ THE DISTINGUISHER IS DECLARATION ORDER. W-GRP is declared
      *> FIRST and holds 5 / 4 / 1 / 4 — different in every operand. A
      *> compiler that keeps only the base word of the operand and then
      *> resolves it by first match binds W-GRP's items, and this fixture
      *> was written because that is exactly what WiseOwl COBOL did: the
      *> IN/OF qualifier was accepted by the grammar and discarded by the
      *> binder, so the whole page model was built on another data item's
      *> value with no diagnostic at any stage (kb/Work PB489, measured).
      *> Under that defect PRTQ has page size 5, footing 4, top margin 1
      *> and bottom margin 4, so BOTH observables below diverge: the
      *> end-of-page branches change (a 5-line body is not reached by
      *> three single-line advances) and so do the line numbers.
      *>
      *> OBSERVABLE 1 — THE END-OF-PAGE BRANCH PER WRITE, which is what
      *> makes the FOOTING operand visible at all (§2023:13.18.34.4 GR1: the
      *> footing start is the one phrase that is NOT part of the logical
      *> page size, so it can only be seen through the end-of-page
      *> condition). §2023:13.18.34.4 GR7d sets LINAGE-COUNTER to one at
      *> OPEN OUTPUT and GR7 c) 2 adds each advance, so on a 2-line body
      *> with the footing start at 2 every one of the three writes leaves
      *> the counter in the footing area or past the page size — the
      *> §2023:14.9.51.4 GR26b and GR26 a) arms respectively, both of which
      *> raise the end-of-page condition. All six branches are therefore
      *> EOP, on both files.
      *>
      *> OBSERVABLE 2 — THE LINES ON THE MEDIUM, which is what makes the
      *> TOP and BOTTOM operands visible (a margin has no effect on the
      *> counter). The derivation of the three line numbers for exactly
      *> this geometry is the one already recorded in
      *> conformance-suite/cases/13.18.34-LINAGE/pb523_linage_margins_on_the_medium_85.cob —
      *> LINAGE 2 / TOP 3 / BOTTOM 2, three WRITEs AFTER ADVANCING 1 LINE:
      *> lines 1-4 blank, AAAA on line 5, lines 6-10 blank, BBBB on line
      *> 11, CCCC on line 12. The reader counts line feeds, because the
      *> line end of a LINAGE file is the host newline (CR LF or LF:
      *> docs/CONFORMANCE.md A.1 item 146 (c'), kb/Work PB1664), so a
      *> byte offset would differ by host and a line number does not.
      *> The FOOTING phrase does not move them: GR1 — "The logical page
      *> size is the sum of the values referenced by each phrase except
      *> the FOOTING phrase."
      *>   python scripts/spec/cite.py --check 13.18.34.4 "The logical
      *>   page size is the sum of the values referenced by each phrase
      *>   except the FOOTING phrase."   -> OK  §2023:13.18.34.4 GR1
      *>
      *> EDITION. The LINAGE clause, its four operands and §2023:8.4.2.2's
      *> qualification rules are present in all four supported editions,
      *> so there is ONE copy of this fixture and it sits at the earliest
      *> of them; the behaviour does not differ by edition. The reader is
      *> a plain record-sequential FD over a one-character record, not
      *> ORGANIZATION LINE SEQUENTIAL, because that phrase is COBOL-2023
      *> (§2023:12.4.5.10.3 GR2) and would not compile here.
      *>
      *> THE OPTIONAL WORDS, IN THE SAME COMPARISON. §2023:13.18.34.2's figure
      *> underlines LINAGE, FOOTING, TOP and BOTTOM and NOTHING else, so
      *> IS, LINES, WITH, AT and the two `LINES AT` are optional words:
      *>   python scripts/spec/cite.py --check 8.3.2.4.3 "uppercase words
      *>   that are not underlined are called optional words and may be
      *>   specified at the user's option with no effect on the semantics
      *>   of the format"   -> OK  §2023:8.3.2.4.3 (Optional words)
      *> PRTL therefore
      *> writes the MINIMUM spelling — `LINAGE 2 FOOTING 2 TOP 3 BOTTOM 2`
      *> — while PRTQ writes every optional word, so the two files also
      *> assert that the two spellings are the SAME clause. A grammar that
      *> required any of those words would not compile this fixture at all.
      *>
      *> ⛔ WHY EACH WRITE IS PRECEDED BY ITS OWN MOVE — §2023:14.9.51.4 GR4
      *> makes the released record no longer available in the record area
      *> unless the file is named in a SAME RECORD AREA clause, and
      *> neither file is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB489Q.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTL ASSIGN TO "pb489q-l.prt".
           SELECT PRTQ ASSIGN TO "pb489q-q.prt".
           SELECT RDF ASSIGN TO "pb489q-l.prt".
           SELECT RDG ASSIGN TO "pb489q-q.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTL LINAGE 2 FOOTING 2 TOP 3 BOTTOM 2.
       01 L-REC PIC X(4).
       FD PRTQ LINAGE IS PG-SZ OF R-GRP LINES
               WITH FOOTING AT FT-AT OF R-GRP
               LINES AT TOP TP-MG OF R-GRP
               LINES AT BOTTOM BT-MG OF R-GRP.
       01 Q-REC PIC X(4).
       FD RDF.
       01 F-CHAR PIC X.
       FD RDG.
       01 G-CHAR PIC X.
       WORKING-STORAGE SECTION.
       01 W-GRP.
          05 PG-SZ PIC 99 VALUE 5.
          05 FT-AT PIC 99 VALUE 4.
          05 TP-MG PIC 99 VALUE 1.
          05 BT-MG PIC 99 VALUE 4.
       01 R-GRP.
          05 PG-SZ PIC 99 VALUE 2.
          05 FT-AT PIC 99 VALUE 2.
          05 TP-MG PIC 99 VALUE 3.
          05 BT-MG PIC 99 VALUE 2.
       01 POSN PIC 9(4) VALUE 0.
       01 EOF-SW PIC 9 VALUE 0.
       01 AT-A PIC 9(4) VALUE 0.
       01 AT-B PIC 9(4) VALUE 0.
       01 AT-C PIC 9(4) VALUE 0.
       01  AT-A-E PIC ZZZ9.
       01  AT-B-E PIC ZZZ9.
       01  AT-C-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRTL.
           MOVE "AAAA" TO L-REC.
           WRITE L-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "L1 EOP"
               NOT AT END-OF-PAGE DISPLAY "L1 NOEOP"
           END-WRITE.
           MOVE "BBBB" TO L-REC.
           WRITE L-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "L2 EOP"
               NOT AT END-OF-PAGE DISPLAY "L2 NOEOP"
           END-WRITE.
           MOVE "CCCC" TO L-REC.
           WRITE L-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "L3 EOP"
               NOT AT END-OF-PAGE DISPLAY "L3 NOEOP"
           END-WRITE.
           CLOSE PRTL.
           OPEN OUTPUT PRTQ.
           MOVE "AAAA" TO Q-REC.
           WRITE Q-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "Q1 EOP"
               NOT AT END-OF-PAGE DISPLAY "Q1 NOEOP"
           END-WRITE.
           MOVE "BBBB" TO Q-REC.
           WRITE Q-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "Q2 EOP"
               NOT AT END-OF-PAGE DISPLAY "Q2 NOEOP"
           END-WRITE.
           MOVE "CCCC" TO Q-REC.
           WRITE Q-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "Q3 EOP"
               NOT AT END-OF-PAGE DISPLAY "Q3 NOEOP"
           END-WRITE.
           CLOSE PRTQ.
           MOVE 0 TO POSN. MOVE 0 TO EOF-SW.
           MOVE 0 TO AT-A. MOVE 0 TO AT-B. MOVE 0 TO AT-C.
           OPEN INPUT RDF.
           PERFORM UNTIL EOF-SW = 1
               READ RDF
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       IF F-CHAR = SYM-X0A
                           ADD 1 TO POSN
                       END-IF
                       IF F-CHAR = "A" AND AT-A = 0
                           COMPUTE AT-A = POSN + 1
                       END-IF
                       IF F-CHAR = "B" AND AT-B = 0
                           COMPUTE AT-B = POSN + 1
                       END-IF
                       IF F-CHAR = "C" AND AT-C = 0
                           COMPUTE AT-C = POSN + 1
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RDF.
           MOVE AT-A TO AT-A-E
           MOVE AT-B TO AT-B-E
           MOVE AT-C TO AT-C-E
           DISPLAY "L A=" AT-A-E " B=" AT-B-E " C=" AT-C-E.
           MOVE 0 TO POSN. MOVE 0 TO EOF-SW.
           MOVE 0 TO AT-A. MOVE 0 TO AT-B. MOVE 0 TO AT-C.
           OPEN INPUT RDG.
           PERFORM UNTIL EOF-SW = 1
               READ RDG
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       IF G-CHAR = SYM-X0A
                           ADD 1 TO POSN
                       END-IF
                       IF G-CHAR = "A" AND AT-A = 0
                           COMPUTE AT-A = POSN + 1
                       END-IF
                       IF G-CHAR = "B" AND AT-B = 0
                           COMPUTE AT-B = POSN + 1
                       END-IF
                       IF G-CHAR = "C" AND AT-C = 0
                           COMPUTE AT-C = POSN + 1
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RDG.
           MOVE AT-A TO AT-A-E
           MOVE AT-B TO AT-B-E
           MOVE AT-C TO AT-C-E
           DISPLAY "Q A=" AT-A-E " B=" AT-B-E " C=" AT-C-E.
           EXIT PROGRAM.
       END PROGRAM PB489Q.
      *>--- test
      *> id: pb686_linage_gr26_boundary_85
      *> rules: [GR-13.18.34.4-2, GR-13.18.34.4-3, GR-14.9.51.4-26]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.51.4 GR26 a)/b) AT THE BOUNDARY — THE COBOL-85 TWIN
      *> of conformance-suite/cases/13.18.34-LINAGE/pb686_linage_gr26_boundary.cob.
      *>
      *> ⚖ THE DETERMINATION IS EDITION-INDEPENDENT, AND THIS FIXTURE
      *> IS WHAT MAKES THAT A MEASUREMENT RATHER THAN AN ASSERTION.
      *> docs/CONFORMANCE.md §4, "DETERMINATION — the §2023:14.9.51.4 GR26
      *> a)/b) boundary at LINAGE-COUNTER = page size" (kb/Work PB686)
      *> resolves a contradiction between GR26's printed arms and
      *> §2023:13.18.34.4 GR1/GR2/GR3/GR7. The 2023 twin carries the full
      *> derivation with its cite.py --check lines; it is not repeated
      *> here, because one rule belongs in one place. What is asserted
      *> HERE is that the boundary answers identically at --std 85.
      *>
      *> WHY IT SHOULD. docs/VERSION_CHANGE_REFERENCE.md records every
      *> edition delta on this material, and there is NO entry for
      *> GR26 a)/b), for the footing area of §2023:13.18.34.4 GR3, or for
      *> the LINAGE-COUNTER rules of GR7. The one WRITE/END-OF-PAGE
      *> delta it does record is Table 1 item 37 (2014→2023): what
      *> happens when an end-of-page condition occurs and NO
      *> END-OF-PAGE phrase is specified. Every WRITE below specifies
      *> BOTH the AT and the NOT AT phrase, so item 37 cannot reach
      *> this fixture and the two goldens are comparable line for
      *> line. The inventory rows GR-13.18.34.4-2, GR-13.18.34.4-3 and
      *> GR-14.9.51.4-26 all carry editions 85,2002,2014,2023; this
      *> fixture is the evidence for the 85 end of that claim.
      *>
      *> The PLN file repeats the FTG boundary through the PLAIN-WRITE
      *> entry point (§2023:13.18.34.4 GR7c 3 — an omitted ADVANCING
      *> phrase increments the counter by one), because the boundary
      *> comparison is reachable from more than one WRITE entry point
      *> and a one-arm fix is this repo's most reproducible defect.
      *>
      *> EXPECTED VALUES. Byte-identical to the 2023 twin's .out apart
      *> from nothing at all — the same seventeen lines, derived from
      *> §2023:13.18.34.4 GR7d (1 at OPEN OUTPUT), GR7 c) 2 (+1 per
      *> ADVANCING 1 LINE), GR7 c) 4 (reset to 1 on the overflow
      *> reposition), §2023:13.18.34.4 GR3 (the footing area includes the
      *> page-size line), §2023:13.18.34.4 GR1 (no FOOTING phrase ⇒ no
      *> end-of-page condition independent of page overflow) and
      *> §2023:14.9.51.4 GR26 as the determination reads it (arm a) at
      *> counter > page size, arm b) over [footing start, page size]).
      *> The two ⚖ lines are F3 (EOP with LC=  4, not LC=  1) and N3
      *> (NO-EOP with LC=  4): under the rejected literal reading of
      *> GR26 a) both would read EOP with LC=  1, and the last line of
      *> every page body would be unwritable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB686EOPB85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FTG ASSIGN TO "pb686b85-f.prt".
           SELECT NFT ASSIGN TO "pb686b85-n.prt".
           SELECT PLN ASSIGN TO "pb686b85-p.prt".
       DATA DIVISION.
       FILE SECTION.
       FD FTG LINAGE IS 4 LINES WITH FOOTING AT 3.
       01 F-REC PIC X(4).
       FD NFT LINAGE IS 4 LINES.
       01 N-REC PIC X(4).
       FD PLN LINAGE IS 4 LINES WITH FOOTING AT 3.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 LF PIC 9(3).
       01 LN PIC 9(3).
       01 LP PIC 9(3).
       01  LF-E PIC ZZ9.
       01  LN-E PIC ZZ9.
       01  LP-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FTG.
           OPEN OUTPUT NFT.
           OPEN OUTPUT PLN.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LF TO LF-E
           MOVE LN TO LN-E
           DISPLAY "OPEN F=" LF-E " N=" LN-E.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F1 EOP"
               NOT AT END-OF-PAGE DISPLAY "F1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F1 LC=" LF-E.
           MOVE "BBBB" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F2 EOP"
               NOT AT END-OF-PAGE DISPLAY "F2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F2 LC=" LF-E.
           MOVE "CCCC" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F3 EOP"
               NOT AT END-OF-PAGE DISPLAY "F3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F3 LC=" LF-E.
           MOVE "DDDD" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F4 EOP"
               NOT AT END-OF-PAGE DISPLAY "F4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LF TO LF-E
           DISPLAY "F4 LC=" LF-E.
           MOVE "EEEE" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N1 EOP"
               NOT AT END-OF-PAGE DISPLAY "N1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N1 LC=" LN-E.
           MOVE "FFFF" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N2 EOP"
               NOT AT END-OF-PAGE DISPLAY "N2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N2 LC=" LN-E.
           MOVE "GGGG" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N3 EOP"
               NOT AT END-OF-PAGE DISPLAY "N3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N3 LC=" LN-E.
           MOVE "HHHH" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N4 EOP"
               NOT AT END-OF-PAGE DISPLAY "N4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           MOVE LN TO LN-E
           DISPLAY "N4 LC=" LN-E.
           MOVE "IIII" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P1 EOP"
               NOT AT END-OF-PAGE DISPLAY "P1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P1 LC=" LP-E.
           MOVE "JJJJ" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P2 EOP"
               NOT AT END-OF-PAGE DISPLAY "P2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P2 LC=" LP-E.
           MOVE "KKKK" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P3 EOP"
               NOT AT END-OF-PAGE DISPLAY "P3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P3 LC=" LP-E.
           MOVE "LLLL" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P4 EOP"
               NOT AT END-OF-PAGE DISPLAY "P4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           MOVE LP TO LP-E
           DISPLAY "P4 LC=" LP-E.
           CLOSE FTG.
           CLOSE NFT.
           CLOSE PLN.
           EXIT PROGRAM.
       END PROGRAM PB686EOPB85.
      *>--- test
      *> id: pb686_linage_gr26_boundary
      *> rules: [GR-13.18.34.4-2, GR-13.18.34.4-3, GR-14.9.51.4-26, GR-14.9.51.4-28]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.51.4 GR26 a)/b) AT THE BOUNDARY — a WRITE that lands
      *> the LINAGE-COUNTER exactly ON the page size.
      *>
      *> ⚖ THIS FIXTURE PINS AN ADJUDICATED DETERMINATION, NOT A
      *> LITERAL RULE. docs/CONFORMANCE.md §4, "DETERMINATION — the
      *> §2023:14.9.51.4 GR26 a)/b) boundary at LINAGE-COUNTER = page size"
      *> (kb/Work PB686). GR26's two arms, as PRINTED, cannot both be
      *> honoured at that one counter value; this fixture pins the
      *> reading the determination adopts, and the two lines marked
      *> ⚖ below are the ones that distinguish it from the rejected
      *> literal reading. Do not re-baseline them from an oracle.
      *>
      *> THE CONTRADICTION, IN THE STANDARD'S OWN WORDS.
      *>   python scripts/spec/cite.py --check 14.9.51.4 "an end-of-page
      *>   condition occurs when the lines written by a WRITE statement
      *>   do not fit within the current page body"
      *>   -> OK  §2023:14.9.51.4 GR26  (General rules)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "This occurs
      *>   when the associated LINAGE-COUNTER is equal to or exceeds
      *>   the page size."     -> OK  §2023:14.9.51.4 GR26  (General rules)
      *>   python scripts/spec/cite.py --check 14.9.51.4 "equal to or
      *>   exceeds the current value of the footing start and is less
      *>   than the page size" -> OK  §2023:14.9.51.4 GR26  (General rules)
      *> Arm a) fires at counter >= page size; arm b) is clamped to
      *> counter < page size. Read literally, a write landing ON the
      *> page size is arm a): page overflow, the record pushed to the
      *> first line of the NEXT logical page, counter reset to one.
      *>
      *> WHY THAT LITERAL READING IS REJECTED. It contradicts three
      *> other rules, each of which this fixture also exercises.
      *>   python scripts/spec/cite.py --check 13.18.34.4 "specifies
      *>   the number of lines that may be written or spaced on the
      *>   logical page"       -> OK  §2023:13.18.34.4 GR2  (General rules)
      *> GR2 makes all `page size` lines writable. Under the literal
      *> reading the line NUMBERED page size can never receive a
      *> record from an AFTER-advancing write — it is pushed to the
      *> next page — so a 4-line body would hold at most 3 written
      *> lines, on every page, forever.
      *>   python scripts/spec/cite.py --check 13.18.34.4 "The footing
      *>   area is the area of the page body between the footing start
      *>   and the page size, inclusive."
      *>                       -> OK  §2023:13.18.34.4 GR3  (General rules)
      *> GR3 puts the page-size line INSIDE the footing area. Arm b)'s
      *> "less than the page size" clamp excludes exactly that line, so
      *> b) could never fire on the last line GR3 gives it.
      *>   python scripts/spec/cite.py --check 13.18.34.4 "the value of
      *>   LINAGE-COUNTER is implicitly incremented to exceed the value
      *>   specified by integer-1"
      *>                       -> OK  §2023:13.18.34.4 GR7a  (General rules)
      *> And GR7's ADVANCING PAGE rule is the standard's own way of
      *> making arm a) fire: it says the counter is implicitly
      *> incremented to EXCEED integer-1 — not to equal it. Equality
      *> would have sufficed had equality been the trigger.
      *>
      *> THE DETERMINATION. Both arms are evaluated on the counter the
      *> write's advancing operation produces, and the boundary is
      *> STRICT: counter > page size is arm a) (the lines do not fit —
      *> GR26's own lead sentence); footing start <= counter <=
      *> page size is arm b) (GR3's inclusive footing area). The arms
      *> stay a partition, and GR1/GR2/GR3/GR7 all come out true.
      *>
      *> WHAT THIS FIXTURE ASSERTS, LINE BY LINE. Two files, one page
      *> size (4), differing only in the FOOTING phrase; four writes
      *> each, every one AFTER ADVANCING 1 LINE so the counter is a
      *> pure function of GR7 and no plain-WRITE equivalence is in
      *> play.
      *>   python scripts/spec/cite.py --check 13.18.34.4 "The value of
      *>   LINAGE-COUNTER is automatically set to one at the time an
      *>   OPEN statement with the OUTPUT phrase is executed for the
      *>   associated file."   -> OK  §2023:13.18.34.4 GR7a
      *>   python scripts/spec/cite.py --check 13.18.34.4 "the
      *>   LINAGE-COUNTER is incremented by the value of the integer
      *>   specified in the ADVANCING phrase"
      *>                       -> OK  §2023:13.18.34.4 GR7a
      *>   python scripts/spec/cite.py --check 13.18.34.4 "The value of
      *>   LINAGE-COUNTER is automatically reset to one when the device
      *>   is repositioned to the first line that may be written on for
      *>   each of the succeeding logical pages."
      *>                       -> OK  §2023:13.18.34.4 GR7a
      *> GR7d gives 1 at OPEN OUTPUT; each write adds 1 (GR7 c) 2);
      *> the overflow write resets to 1 (GR7 c) 4).
      *>
      *> FTG (FOOTING AT 3):
      *>   F1 counter 2 — below the footing start, inside the body:
      *>      neither arm. NOT AT END-OF-PAGE runs.
      *>   F2 counter 3 — arm b), the footing area's first line.
      *>   F3 counter 4 — ⚖ THE BOUNDARY. Arm b) under the
      *>      determination (4 is in [3,4]); the counter is NOT reset,
      *>      so LC reads 004. The literal reading would print
      *>      "F3 EOP LC=001".
      *>   F4 counter would be 5 > 4 — arm a). Reposition to line one
      *>      of the next page, LC reads 001.
      *> NFT (no FOOTING phrase):
      *>   python scripts/spec/cite.py --check 13.18.34.4 "If the
      *>   FOOTING phrase is not specified, no end-of-page condition
      *>   independent of the page overflow condition exists."
      *>                       -> OK  §2023:13.18.34.4 GR1  (General rules)
      *>   N1, N2 counters 2, 3 — no independent end-of-page exists
      *>      and the lines fit: NOT AT END-OF-PAGE runs.
      *>   N3 counter 4 — ⚖ THE BOUNDARY WITHOUT A FOOTING PHRASE.
      *>      GR1 leaves no independent condition and GR2 says the
      *>      line may be written, so NOTHING is raised. The literal
      *>      reading would print "N3 EOP LC=001", i.e. it would make
      *>      the last line of every page body unwritable even for a
      *>      file that never mentions FOOTING. This is the arm of the
      *>      dispatch a FOOTING-only fixture cannot see.
      *>   N4 counter would be 5 > 4 — arm a), LC reads 001.
      *>
      *> PLN (FOOTING AT 3, driven by PLAIN WRITE statements) — THE
      *> SECOND ENTRY POINT THAT CAN LAND ON THE BOUNDARY. A WRITE
      *> with no ADVANCING phrase reaches the counter by a different
      *> rule:
      *>   python scripts/spec/cite.py --check 13.18.34.4 "When the
      *>   ADVANCING phrase of the WRITE statement is not specified,
      *>   the LINAGE-COUNTER is incremented by the value one."
      *>                       -> OK  §2023:13.18.34.4 GR7a
      *> so P1..P4 must step 2, 3, 4, 1 and raise exactly what F1..F4
      *> raise. The RECORD sits on a different physical line than it
      *> does on FTG — §2023:14.9.51.4 GR25 makes an omitted ADVANCING
      *> phrase act as AFTER ADVANCING 1 LINE, and the connector
      *> reaches that through its print path — but the end-of-page
      *> condition is a function of the COUNTER, so the displayed
      *> answers are identical. Asserting that identity is the point:
      *> this repo's most reproducible defect is a dispatch with two
      *> arms and only one of them fixed, and the boundary comparison
      *> is reached from more than one WRITE entry point.
      *>
      *> observes a completed write and the counter it left behind:
      *>   python scripts/spec/cite.py --check 14.9.51.4 "When an
      *>   end-of-page condition occurs, the WRITE statement is
      *>   successful"        -> OK  §2023:14.9.51.4 GR27  (General rules)
      *>
      *> ⛔ WHY EACH WRITE HAS ITS OWN MOVE:
      *>   python scripts/spec/cite.py --check 14.9.51.4 "The logical
      *>   record released by the successful execution of the WRITE
      *>   statement is no longer available in the record area"
      *>                       -> OK  §2023:14.9.51.4 GR4  (General rules)
      *> Neither file is in a SAME RECORD AREA clause, so a second
      *> WRITE of the same record item without an intervening MOVE
      *> would release an area the standard has declared unavailable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB686EOPB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FTG ASSIGN TO "pb686b-f.prt".
           SELECT NFT ASSIGN TO "pb686b-n.prt".
           SELECT PLN ASSIGN TO "pb686b-p.prt".
       DATA DIVISION.
       FILE SECTION.
       FD FTG LINAGE IS 4 LINES WITH FOOTING AT 3.
       01 F-REC PIC X(4).
       FD NFT LINAGE IS 4 LINES.
       01 N-REC PIC X(4).
       FD PLN LINAGE IS 4 LINES WITH FOOTING AT 3.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 LF PIC 9(3).
       01 LN PIC 9(3).
       01 LP PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FTG.
           OPEN OUTPUT NFT.
           OPEN OUTPUT PLN.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           DISPLAY "OPEN F=" LF " N=" LN.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F1 EOP"
               NOT AT END-OF-PAGE DISPLAY "F1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           DISPLAY "F1 LC=" LF.
           MOVE "BBBB" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F2 EOP"
               NOT AT END-OF-PAGE DISPLAY "F2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           DISPLAY "F2 LC=" LF.
           MOVE "CCCC" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F3 EOP"
               NOT AT END-OF-PAGE DISPLAY "F3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           DISPLAY "F3 LC=" LF.
           MOVE "DDDD" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "F4 EOP"
               NOT AT END-OF-PAGE DISPLAY "F4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF FTG TO LF.
           DISPLAY "F4 LC=" LF.
           MOVE "EEEE" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N1 EOP"
               NOT AT END-OF-PAGE DISPLAY "N1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           DISPLAY "N1 LC=" LN.
           MOVE "FFFF" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N2 EOP"
               NOT AT END-OF-PAGE DISPLAY "N2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           DISPLAY "N2 LC=" LN.
           MOVE "GGGG" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N3 EOP"
               NOT AT END-OF-PAGE DISPLAY "N3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           DISPLAY "N3 LC=" LN.
           MOVE "HHHH" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "N4 EOP"
               NOT AT END-OF-PAGE DISPLAY "N4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF NFT TO LN.
           DISPLAY "N4 LC=" LN.
           MOVE "IIII" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P1 EOP"
               NOT AT END-OF-PAGE DISPLAY "P1 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           DISPLAY "P1 LC=" LP.
           MOVE "JJJJ" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P2 EOP"
               NOT AT END-OF-PAGE DISPLAY "P2 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           DISPLAY "P2 LC=" LP.
           MOVE "KKKK" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P3 EOP"
               NOT AT END-OF-PAGE DISPLAY "P3 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           DISPLAY "P3 LC=" LP.
           MOVE "LLLL" TO P-REC.
           WRITE P-REC
               AT END-OF-PAGE DISPLAY "P4 EOP"
               NOT AT END-OF-PAGE DISPLAY "P4 NO-EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF PLN TO LP.
           DISPLAY "P4 LC=" LP.
           CLOSE FTG.
           CLOSE NFT.
           CLOSE PLN.
           GOBACK.
       END PROGRAM PB686EOPB.
      *>--- test
      *> id: pb526_linage_ec_condition_85
      *> rules: [GR-13.18.34.4-3, GR-13.18.34.4-6, DOC-A.1-110]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> The COBOL-85 EDITION TWIN of
      *> conformance-suite/cases/9.1.13.11-Implementor-defined-condition-with-unsuccessful-completion/pb526_linage_ec_condition,
      *> which carries the 2002 and 2023 derivation and every cite.py --check
      *> line. CORRECTED by kb/Work PB5845: this twin used to expect the 2002
      *> continuation at COBOL-85 too (B-OPEN 90, then the WRITE 90 and the
      *> CLOSE 00 on a file the OPEN had left open), and 1985 does not give it.
      *>
      *> WHAT 1985 DETERMINES, each text checked with scripts/spec/cite.py:
      *>  - VII.3.7.4 GR3: "The value must be greater than zero and not
      *>    greater than integer-1" (the footing start; integer-1 is the
      *>    page body).
      *>  - VII.1.3.5 GR5, an I-O status of 9x: "The input-output statement
      *>    was unsuccessfully executed as a result of a condition that is
      *>    specified by the implementor". The implementation's value for the
      *>    violation is 90 (docs/conformance/7/DOC-A.1-110.md), so the OPEN
      *>    is unsuccessful.
      *>  - VII.4.3.4 GR1: "The successful execution of an OPEN statement
      *>    determines the availability of the file and results in the file
      *>    being in an open mode". So the file is not open after the 90.
      *>  - VII.1.3.5 GRL2.4 g) and b): a WRITE attempted on a file not open
      *>    in the output or extend mode is 48, a CLOSE attempted for a file
      *>    not in the open mode is 42. GRL2.5 forbids a 9x for a condition a
      *>    4x names, so the WRITE is 48, never the 90 it answered before.
      *> The 2002 and later continuation (the counter at 0 until the CLOSE,
      *> every later WRITE raising EC-I-O-LINAGE) is NOT in the 1985 text, so
      *> the old A legs, which wrote after a value broke the page and expected
      *> LINAGE-COUNTER 0 and a latched 90, are not pinned here; an OPEN
      *> refusal with a zero page body is pinned by
      *> conformance-suite/cases/VII.4.3@1985-OPEN-STATEMENT/pb5845_linage_open_refused_85.
      *> LINAGE-COUNTER of a file that is not open has no value in 1985, so
      *> it is shown only while the file is open.
      *>
      *> Expected, in order:
      *>  A-OPEN 00 LC 1 (VII.3.7.4 GR9 d); A-W1 00 LC 2 (GR9 c 3).
      *>  B-OPEN (footing 0, body 5): USE-B 90, 90. B-W1: USE-B 48, 48.
      *>  B-CLOSE: USE-B 42, 42. B-REOPEN (footing 3): 00, LC 1. B-W2
      *>  ADVANCING 2 puts the counter at 3, the footing start, so the
      *>  AT END-OF-PAGE imperative runs: B-EOP2, 00, LC 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB526E85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPA ASSIGN TO "pb526e85-a.prt"
               FILE STATUS IS FS-A.
           SELECT LPB ASSIGN TO "pb526e85-b.prt"
               FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD LPA LINAGE IS 2 LINES.
       01 A-REC PIC X(4).
       FD LPB LINAGE IS 5 LINES WITH FOOTING AT WS-FT.
       01 B-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-FT PIC 99  VALUE 0.
       01 FS-A  PIC XX  VALUE "??".
       01 FS-B  PIC XX  VALUE "??".
       01 LA    PIC 9(3).
       01 LB    PIC 9(3).
       01  LA-E PIC ZZ9.
       01  LB-E PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-B-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON LPB.
       ERR-B-PARA.
           DISPLAY "USE-B FS=" FS-B.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-P.
           OPEN OUTPUT LPA.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           MOVE LA TO LA-E
           DISPLAY "A-OPEN FS=" FS-A " LC=" LA-E.
           MOVE "AAAA" TO A-REC.
           WRITE A-REC.
           MOVE LINAGE-COUNTER OF LPA TO LA.
           MOVE LA TO LA-E
           DISPLAY "A-W1 FS=" FS-A " LC=" LA-E.
           CLOSE LPA.
           OPEN OUTPUT LPB.
           DISPLAY "B-OPEN FS=" FS-B.
           MOVE "EEEE" TO B-REC.
           WRITE B-REC AFTER ADVANCING 2 LINES.
           DISPLAY "B-W1 FS=" FS-B.
           CLOSE LPB.
           DISPLAY "B-CLOSE FS=" FS-B.
           MOVE 3 TO WS-FT.
           OPEN OUTPUT LPB.
           MOVE LINAGE-COUNTER OF LPB TO LB.
           MOVE LB TO LB-E
           DISPLAY "B-REOPEN FS=" FS-B " LC=" LB-E.
           MOVE "FFFF" TO B-REC.
           WRITE B-REC AFTER ADVANCING 2 LINES
               AT END-OF-PAGE DISPLAY "B-EOP2"
               NOT AT END-OF-PAGE DISPLAY "B-NOEOP2"
           END-WRITE.
           MOVE LINAGE-COUNTER OF LPB TO LB.
           MOVE LB TO LB-E
           DISPLAY "B-W2 FS=" FS-B " LC=" LB-E.
           CLOSE LPB.
           EXIT PROGRAM.
       END PROGRAM PB526E85.
      *>--- test
      *> id: pb7007_linage_violation_latch_2002
      *> rules: [GR-13.18.34.4-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB7007 - the 2002 and later continuation of a LINAGE
      *> violation, the edition twin of
      *> VII.3.7@1985-LINAGE-CLAUSE/pb7007_linage_violation_then_advancing_page_85.
      *> §2023:13.18.34.4 GR6 (cite.py: OK): after a value that does
      *> not conform, "the LINAGE-COUNTER is set to 0 and remains at
      *> that value until the file is closed; and all subsequent WRITE
      *> statements referencing the file cause the EC-I-O-LINAGE
      *> exception condition to continue to exist until the file is
      *> closed" (§2002:13.16.32.3 GR6 the same, cite.py: OK).
      *> Derivation: O1 00; W1 00, counter 2; W2 (W-N 0) 90, counter
      *> 0; W3 90; W4 (W-N 5 again, ADVANCING PAGE) 90, counter 0,
      *> since the exception continues to exist; W5 90; C1 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7007B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7007B.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS W-N LINES WITH FOOTING AT W-F.
       01  F1R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  W-N PIC 99 VALUE 5.
       01  W-F PIC 99 VALUE 3.
       01  LC PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1P.
           DISPLAY "USE " ST.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT F1.
           DISPLAY "O1 " ST.
           MOVE "L1  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W1 " ST " " LC.
           MOVE 0 TO W-N.
           MOVE "L2  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W2 " ST " " LC.
           MOVE "L3  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W3 " ST " " LC.
           MOVE 5 TO W-N.
           MOVE "L4  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W4 " ST " " LC.
           MOVE "L5  " TO F1R.
           WRITE F1R.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W5 " ST " " LC.
           CLOSE F1.
           DISPLAY "C1 " ST.
           GOBACK.
       END PROGRAM PB7007B.
      *>--- test
      *> id: pb5801_linage_level66
      *> rules: [SR-13.18.34.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5801. §2023:13.18.34.3 SR2: each data-name shall
      *>   reference an "elementary unsigned numeric integer" item. Each is
      *>   a level 66 entry renaming one PIC 99 item, and §2023:13.18.45.4
      *>   GR1 gives it "all of the data attributes of data-name-2", so
      *>   each operand is legal.
      *> DERIVATION. Page body 5 (L66), footing area from line 3 (F66).
      *>   §2023:13.18.34.4 GR7d: LINAGE-COUNTER "is automatically set
      *>   to one at the time an OPEN statement with the OUTPUT phrase is
      *>   executed"; GR7 c) 2.: each WRITE BEFORE ADVANCING 1 LINE adds
      *>   1: 2, then 3. §2023:14.9.51.4 GR26b: the end-of-page condition
      *>   occurs when "the associated LINAGE-COUNTER is equal to or
      *>   exceeds the current value of the footing start": not on the
      *>   first WRITE (2), on the second (3).
      *> Fails if the compiler ends with an exception (it did, kb/Work
      *>   PB5801) or reads a LINAGE value from anywhere but the storage
      *>   each 66 entry renames.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801L2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO P5801L2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LINAGE IS L66 LINES WITH FOOTING AT F66
               LINES AT TOP T66 LINES AT BOTTOM B66.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  G1.
           02  G-L PIC 99 VALUE 5.
           02  G-F PIC 99 VALUE 3.
           02  G-T PIC 99 VALUE 1.
           02  G-B PIC 99 VALUE 1.
       66  L66 RENAMES G-L.
       66  F66 RENAMES G-F.
       66  T66 RENAMES G-T.
       66  B66 RENAMES G-B.
       01  W-LC PIC 9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE LINAGE-COUNTER TO W-LC.
           DISPLAY "OPEN " W-LC.
           MOVE "LINE ONE" TO R1.
           WRITE R1 BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP-1"
               NOT AT END-OF-PAGE DISPLAY "NOEOP-1"
           END-WRITE.
           MOVE LINAGE-COUNTER TO W-LC.
           DISPLAY "LC " W-LC.
           MOVE "LINE TWO" TO R1.
           WRITE R1 BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP-2"
               NOT AT END-OF-PAGE DISPLAY "NOEOP-2"
           END-WRITE.
           MOVE LINAGE-COUNTER TO W-LC.
           DISPLAY "LC " W-LC.
           CLOSE F1.
           GOBACK.
       END PROGRAM PB5801L2.
      *>--- test
      *> id: pb524_linage_operand_shapes
      *> rules: [SR-13.18.34.3-2, SR-13.18.34.3-3, 1985-SR-VII.3.7.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB524 - ISO 13.18.34.3, the LINAGE clause syntax rules,
      *> witnessed from the LEGAL side: every operand below satisfies them,
      *> so the program shall compile, and what it prints is fixed by the
      *> general rules.
      *>   python scripts/spec/cite.py --check 13.18.34.3 "Data-name-1,
      *>   data-name-2, data-name-3, and data-name-4 shall reference
      *>   elementary unsigned numeric integer data items"
      *>   -> OK  13.18.34.3 2)  (Syntax rules)
      *>   python scripts/spec/cite.py --check 13.18.34.3 "Integer-2
      *>   shall not be greater than integer-1."
      *>   -> OK  13.18.34.3 3)  (Syntax rules)
      *> SR2 is met by a USAGE DISPLAY PIC 9(3) (PAGE-A's page size) and
      *> by USAGE COMP PIC 99 items (PAGE-B's margins): "numeric integer"
      *> is a class-and-scale rule, not a usage rule. SR3 is met at its
      *> boundary by PAGE-B - FOOTING AT 4 on a page of 4 - because the
      *> rule forbids only GREATER. Neither SR says anything about what a
      *> signed, fractional, alphanumeric or group operand would do,
      *> because each of those is refused at compile time (the negatives
      *> pb524-linage-operand-not-unsigned-integer and
      *> pb524-linage-footing-beyond-page).
      *>
      *> THE EXPECTED LINES. 13.18.34.4 GR7: LINAGE-COUNTER is set to one
      *> by OPEN OUTPUT and "When the ADVANCING phrase of the WRITE
      *> statement is not specified, the LINAGE-COUNTER is incremented by
      *> the value one" (cite.py --check 13.18.34.4 -> OK 7)). So each
      *> WRITE below leaves the counter at 2, then 3.
      *> 14.9.51.4 GR26 b): with a FOOTING phrase an end-of-page condition
      *> occurs "when the associated LINAGE-COUNTER is equal to or exceeds
      *> the current value of the footing start and is less than the page
      *> size" (cite.py --check 14.9.51.4 -> OK 26)).
      *>   PAGE-A: page 7 (PG-SIZE), footing 3. Counter 2 < 3 -> NO-EOP;
      *>           counter 3 >= 3 and < 7 -> EOP.
      *>   PAGE-B: page 4, footing 4. Counters 2 and 3 are both below the
      *>           footing start -> NO-EOP, NO-EOP.
      *> The counters are MOVEd to a work item before DISPLAY so the
      *> printed image is the PIC 9(3) edit of the value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB524POS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAGE-A ASSIGN TO "pb524pa.prt".
           SELECT PAGE-B ASSIGN TO "pb524pb.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PAGE-A LINAGE IS PG-SIZE LINES WITH FOOTING AT 3.
       01 A-REC PIC X(8).
       FD PAGE-B LINAGE IS 4 LINES WITH FOOTING AT 4
                 LINES AT TOP MARGIN-T LINES AT BOTTOM MARGIN-B.
       01 B-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 PG-SIZE  PIC 9(3) VALUE 7.
       01 MARGIN-T PIC 99 COMP VALUE 1.
       01 MARGIN-B PIC 99 COMP VALUE 2.
       01 W-LC     PIC 9(3).
       01 W-EOP    PIC X(6).
       01  W-LC-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PAGE-A PAGE-B.
           MOVE "A1" TO A-REC.
           WRITE A-REC
               AT END-OF-PAGE MOVE "EOP" TO W-EOP
               NOT AT END-OF-PAGE MOVE "NO-EOP" TO W-EOP
           END-WRITE.
           MOVE LINAGE-COUNTER OF PAGE-A TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "A " W-EOP " " W-LC-E.
           MOVE "A2" TO A-REC.
           WRITE A-REC
               AT END-OF-PAGE MOVE "EOP" TO W-EOP
               NOT AT END-OF-PAGE MOVE "NO-EOP" TO W-EOP
           END-WRITE.
           MOVE LINAGE-COUNTER OF PAGE-A TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "A " W-EOP " " W-LC-E.
           MOVE "B1" TO B-REC.
           WRITE B-REC
               AT END-OF-PAGE MOVE "EOP" TO W-EOP
               NOT AT END-OF-PAGE MOVE "NO-EOP" TO W-EOP
           END-WRITE.
           MOVE LINAGE-COUNTER OF PAGE-B TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "B " W-EOP " " W-LC-E.
           MOVE "B2" TO B-REC.
           WRITE B-REC
               AT END-OF-PAGE MOVE "EOP" TO W-EOP
               NOT AT END-OF-PAGE MOVE "NO-EOP" TO W-EOP
           END-WRITE.
           MOVE LINAGE-COUNTER OF PAGE-B TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "B " W-EOP " " W-LC-E.
           CLOSE PAGE-A PAGE-B.
           EXIT PROGRAM.
       END PROGRAM PB524POS.
      *>--- test
      *> id: l1_linage_zero_margins
      *> rules: [SR-13.18.34.3-4]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:13.18.34.3 SR4 LINAGE clause — "Integer-3, integer-4 may
      *> be zero."
      *>   python scripts/spec/cite.py --check 13.18.34.3 "Integer-3,
      *>   integer-4 may be zero."
      *>   -> OK  §2023:13.18.34.3 SR4  (Syntax rules)
      *>
      *> WHAT THE RULE OBLIGES. SR4 is a PERMISSION over integer-3 (the
      *> LINES AT TOP operand) and integer-4 (LINES AT BOTTOM), so the
      *> obligation it places on a compiler is that a LINAGE clause
      *> writing zero for either is CONFORMING SOURCE and shall not be
      *> refused. PRTZ below writes both zeros; if either were rejected
      *> this fixture would not compile, which is the first half of the
      *> assertion.
      *>
      *> THE SECOND HALF — WHAT ZERO MEANS. §2023:13.18.34.4 GR1:
      *>   python scripts/spec/cite.py --check 13.18.34.4 "If the LINES
      *>   AT TOP or LINES AT BOTTOM phrases are not specified, the
      *>   values of these items are zero."
      *>   -> OK  §2023:13.18.34.4 GR1  (General rules)
      *> An omitted phrase HAS the value zero, so a written zero and an
      *> omitted phrase describe the same logical page: PRTZ (explicit
      *> zeros) and PRTN (phrases omitted) both have page size 5 and a
      *> logical page of 5 + 0 + 0 lines. Their LINAGE-COUNTERs must
      *> therefore step identically, and the counter is fully defined
      *> by GR7:
      *>   python scripts/spec/cite.py --check 13.18.34.4 "The value of
      *>   LINAGE-COUNTER is automatically set to one at the time an
      *>   OPEN statement with the OUTPUT phrase is executed for the
      *>   associated file."   -> OK  §2023:13.18.34.4 GR7a
      *>   python scripts/spec/cite.py --check 13.18.34.4 "When the
      *>   ADVANCING phrase of the WRITE statement is not specified,
      *>   the LINAGE-COUNTER is incremented by the value one."
      *>   -> OK  §2023:13.18.34.4 GR7a
      *> GR7d gives 1 at OPEN OUTPUT; each WRITE without an ADVANCING
      *> phrase adds one (GR7c3). Hence 1, 2, 3, 4 on BOTH files. Three
      *> writes keep the counter at 4, inside the page body of 5, so no
      *> page overflow condition arises and nothing here depends on how
      *> a logical page is physically positioned. The FOOTING phrase is
      *> deliberately absent: GR1's closing sentence then leaves no
      *> end-of-page condition independent of page overflow, so the
      *> displayed sequence is a pure function of GR7.
      *>
      *> ⛔ WHY EACH WRITE IS PRECEDED BY ITS OWN MOVE — do not fold
      *> them into a single MOVE before the first WRITE. §2023:14.9.51.4 GR4
      *> empties the record area on every successful WRITE:
      *>   python scripts/spec/cite.py --check 14.9.51.4 "The logical
      *>   record released by the successful execution of the WRITE
      *>   statement is no longer available in the record area unless
      *>   the file-name associated with record-name-1 is specified in
      *>   a SAME RECORD AREA clause."
      *>   -> OK  §2023:14.9.51.4 GR4  (General rules)
      *> Neither file is named in a SAME RECORD AREA clause, so after
      *> each WRITE the contents of Z-REC and N-REC are no longer
      *> available and a second WRITE of the same record item would
      *> release an area the standard has declared unavailable. The
      *> displayed LINAGE-COUNTER values would not change, but the
      *> bytes reaching the file would not be derivable from the rule
      *> text, and a golden may not contain such a statement.
      *>
      *> DISTINGUISHABILITY, STATED HONESTLY. What SR4 itself asserts
      *> is the PERMISSION, and the permission is tested by the fixture
      *> COMPILING: a compiler that refused either zero never reaches
      *> the first DISPLAY. A compiler that reacted to the zeros by
      *> dropping the LINAGE clause altogether also fails to compile,
      *> because GR7 generates a LINAGE-COUNTER only for a file whose
      *> file description entry contains a LINAGE clause, and
      *> LINAGE-COUNTER OF PRTZ would then have no referent.
      *>   ⛔ WHAT THE Z AND N COLUMNS DO NOT SHOW. They cannot detect
      *> margin mishandling, and no claim here should say they do. By
      *> §2023:13.18.34.4 GR1 the phrases omitted on PRTN ARE zero, so PRTZ
      *> and PRTN have the SAME margins; an implementation that folded
      *> the margins into the page body computes 5 + 0 + 0 = 5 on both
      *> files and the two columns stay identical. A zero margin is the
      *> identity, so equality of the columns is blind to how a margin
      *> is handled. What the columns DO pin is §2023:13.18.34.4 GR7d and
      *> GR7c3 — one at OPEN OUTPUT, plus one per WRITE with no
      *> ADVANCING phrase — and their equality pins GR1's "not
      *> specified ... are zero" against an explicitly written zero.
      *> Telling a nonzero margin from a zero one needs a rule that
      *> makes the margin observable; that is not SR4's assertion.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1LNZM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTZ ASSIGN TO "l1lnzm-z.prt".
           SELECT PRTN ASSIGN TO "l1lnzm-n.prt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTZ LINAGE IS 5 LINES LINES AT TOP 0 LINES AT BOTTOM 0.
       01 Z-REC PIC X(4).
       FD PRTN LINAGE IS 5 LINES.
       01 N-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 LZ PIC 9(3).
       01 LN PIC 9(3).
       01  LZ-E PIC ZZ9.
       01  LN-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRTZ.
           OPEN OUTPUT PRTN.
           MOVE LINAGE-COUNTER OF PRTZ TO LZ.
           MOVE LINAGE-COUNTER OF PRTN TO LN.
           MOVE LZ TO LZ-E
           MOVE LN TO LN-E
           DISPLAY "OPEN Z=" LZ-E " N=" LN-E.
           MOVE "AAAA" TO Z-REC.
           MOVE "AAAA" TO N-REC.
           WRITE Z-REC.
           WRITE N-REC.
           MOVE LINAGE-COUNTER OF PRTZ TO LZ.
           MOVE LINAGE-COUNTER OF PRTN TO LN.
           MOVE LZ TO LZ-E
           MOVE LN TO LN-E
           DISPLAY "W1 Z=" LZ-E " N=" LN-E.
           MOVE "AAAA" TO Z-REC.
           MOVE "AAAA" TO N-REC.
           WRITE Z-REC.
           WRITE N-REC.
           MOVE LINAGE-COUNTER OF PRTZ TO LZ.
           MOVE LINAGE-COUNTER OF PRTN TO LN.
           MOVE LZ TO LZ-E
           MOVE LN TO LN-E
           DISPLAY "W2 Z=" LZ-E " N=" LN-E.
           MOVE "AAAA" TO Z-REC.
           MOVE "AAAA" TO N-REC.
           WRITE Z-REC.
           WRITE N-REC.
           MOVE LINAGE-COUNTER OF PRTZ TO LZ.
           MOVE LINAGE-COUNTER OF PRTN TO LN.
           MOVE LZ TO LZ-E
           MOVE LN TO LN-E
           DISPLAY "W3 Z=" LZ-E " N=" LN-E.
           CLOSE PRTZ.
           CLOSE PRTN.
           EXIT PROGRAM.
       END PROGRAM L1LNZM.
