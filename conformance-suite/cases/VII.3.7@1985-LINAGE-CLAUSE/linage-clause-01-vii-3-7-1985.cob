      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w85_pb489_linage_qualified_operands
      *> rules: [1985-FMT-VII.3.7.2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb489_linage_qualified_operands, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   1985-FMT-VII.3.7.2: the general format of clause
      *>     VII.3.7.2 of the 1985 standard (the row's own id).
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
       PROGRAM-ID. PB489Q85.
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
       END PROGRAM PB489Q85.
      *>--- test
      *> id: pb7007_linage_violation_then_advancing_page_85
      *> rules: [1985-GR-VII.1.3.5-5, 1985-GR-VII.3.7.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB7007 - what follows a WRITE ADVANCING PAGE that found
      *> a LINAGE operand at zero, at 1985.
      *> §1985:VII.3.7.4 GR2 (cite.py: OK): "The value must be greater
      *> than zero", so W-N = 0 violates it and the WRITE that finds it
      *> is unsuccessful with the implementor's 9x
      *> (docs/conformance/7/DOC-A.1-110.md: 90; §1985:VII.1.3.5 p3,
      *> cite.py: OK).
      *> §1985:VII.3.7.4 GR7b (cite.py: OK): the values of the data
      *> items, at the time a WRITE with ADVANCING PAGE "is executed",
      *> specify the sections of the next logical page, and the text
      *> has no continuation of a violation, so a WRITE ADVANCING PAGE
      *> made after W-N is 5 again starts a logical page: LINAGE-COUNTER
      *> is reset to one (GR9 c 1: "automatically reset to one",
      *> cite.py: OK) and the next plain WRITE adds one (GR9 c 3).
      *> A WRITE that is not ADVANCING PAGE has no logical page to
      *> write on after the violation and is the same 9x.
      *> Derivation: O1 00; W1 00, counter 2; W2 (W-N 0) 90, USE runs,
      *> counter 0; W3 plain 90, USE runs, counter 0; W4 (W-N 5) 00,
      *> counter 1; W5 00, counter 2; W6 (W-F 9, over the page body
      *> 5: GR3 "not greater than integer-1") 90, counter 0; W7
      *> (W-F 3 again) 00, counter 1; C1 00.
      *> From 2002 the continuation is the text: see
      *> 13.18.34-LINAGE/pb7007_linage_violation_latch_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7007A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7007A.DAT"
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
           MOVE 9 TO W-F.
           MOVE "L6  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W6 " ST " " LC.
           MOVE 3 TO W-F.
           MOVE "L7  " TO F1R.
           WRITE F1R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF F1 TO LC.
           DISPLAY "W7 " ST " " LC.
           CLOSE F1.
           DISPLAY "C1 " ST.
           EXIT PROGRAM.
       END PROGRAM PB7007A.
      *>--- test
      *> id: w85_pb523_linage_margins_on_the_medium_85
      *> rules: [1985-GR-VII.3.7.4-1, 1985-GR-VII.3.7.4-10]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb523_linage_margins_on_the_medium_85, whose rows are
      *>   the later editions' successors of the 1985 rows named
      *>   in `rules`.
      *>   §1985:VII.3.7.4 GR1 "║The LINAGE clause provides a
      *>     means for specifying the size of a logical page"
      *>   §1985:VII.3.7.4 GR10 "║Each logical page is contiguous
      *>     to the next with no additional spacing provided.║"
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
       PROGRAM-ID. PB523L85.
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
       END PROGRAM PB523L85.
      *>--- test
      *> id: g85_bf22_05
      *> rules: [1985-GR-VII.3.7.4-11]
      *> accept: [85]
      *>---
      *> §1985:VII.3.7.4 GR11 - external file connector: every FD has a
      *> LINAGE clause with the same integers and the same external data
      *> items. RULE (cite.py OK GR11, GR11b, GR11c): "all file
      *> description entries in the run unit which are associated with
      *> this file connector must have: a. A LINAGE clause, if any file
      *> description entry has a LINAGE clause. b. The same corresponding
      *> values for integer-1, integer-2, integer-3, and integer-4, if
      *> specified. c. The same corresponding external data items
      *> referenced by data-name-1, ...". The rule binds the programs;
      *> the obligation on the implementation is that a run unit that
      *> OBEYS it works. G85BF2205 and the separately compiled G85BF225S
      *> both describe the EXTERNAL file LF with
      *>   LINAGE IS BF-PG LINES WITH FOOTING AT 8
      *>       LINES AT TOP 1 LINES AT BOTTOM 1
      *> where BF-PG is the SAME EXTERNAL data item (c.) and 8, 1, 1 the
      *> same integers (b.). DERIVATION: §1985:X.4.2.4 GR1 (cite.py OK):
      *> with LINAGE and EXTERNAL "the LINAGE-COUNTER data item is an
      *> external data item", so both programs see one counter.
      *> §1985:VII.3.7.4 GR9d (cite.py OK): OPEN OUTPUT sets it to one;
      *> GR9c 3) (cite.py OK): each WRITE without ADVANCING adds one.
      *>   main OPEN -> 1, main WRITE -> 2, sub WRITE -> 3: SUB LC=0003
      *>   main WRITE -> 4:                               MAIN LC=0004
      *> (page body BF-PG = 10, footing at 8: no page change).
      *> A leg fails if the agreeing FDs are refused, or the connector
      *> or its LINAGE-COUNTER is not shared between the programs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2205.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "G85BF225.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LF IS EXTERNAL
           LINAGE IS BF-PG LINES WITH FOOTING AT 8
               LINES AT TOP 1 LINES AT BOTTOM 1.
       01  LF-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  BF-PG PIC 99 EXTERNAL.
       01  WS-LC PIC 9(4).
       01  WS-LC-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 10 TO BF-PG.
           OPEN OUTPUT LF.
           MOVE "MAIN-1" TO LF-REC.
           WRITE LF-REC.
           CALL "G85BF225S".
           MOVE "MAIN-2" TO LF-REC.
           WRITE LF-REC.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "MAIN LC=" WS-LC-E.
           CLOSE LF.
           EXIT PROGRAM.
       END PROGRAM G85BF2205.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF225S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "G85BF225.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LF IS EXTERNAL
           LINAGE IS BF-PG LINES WITH FOOTING AT 8
               LINES AT TOP 1 LINES AT BOTTOM 1.
       01  LF-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  BF-PG PIC 99 EXTERNAL.
       01  WS-LC PIC 9(4).
       01  WS-LC-E PIC ZZZ9.
       PROCEDURE DIVISION.
       S1.
           MOVE "SUB--1" TO LF-REC.
           WRITE LF-REC.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "SUB LC=" WS-LC-E.
           EXIT PROGRAM.
       END PROGRAM G85BF225S.
      *>--- test
      *> id: pb5300-external-linage-differs
      *> rules: [1985-GR-VII.3.7.4-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5300. §1985:VII.3.7.4 GR11b: the file description entries
      *> associated with an external file connector must have "The same
      *> corresponding values for integer-1, integer-2, integer-3, and
      *> integer-4, if specified". LINAGE 5 against
      *> LINAGE 6: refused (COBOL6847).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5300X3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LINAGE IS 5 LINES.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5300X3S"
           CLOSE SF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5300X3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5300X3S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LINAGE IS 6 LINES.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5300X3S.
      *>--- test
      *> id: pb5638-external-linage-agree
      *> rules: [1985-GR-VII.3.7.4-11]
      *> accept: [85]
      *>---
      *> kb/Work PB5638, the control of its two refusals. §1985:VII.3.7.4
      *> GR11: every entry of an external file connector has a LINAGE
      *> clause (a.) with "The same corresponding external data items
      *> referenced by data-name-1" (c.) and the same integer-2 (b.).
      *> Both entries here write LINAGE IS LN1 LINES WITH FOOTING AT 8,
      *> LN1 the one item of the external record X1 at the same
      *> character positions in both programs: they agree, so the run
      *> unit translates and runs, and the main program displays DONE
      *> after the called one returns (it must fail if GR11 c. refused
      *> one item described in two programs as two items).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5638L3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5638l3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LINAGE IS LN1 LINES WITH FOOTING AT 8.
       01  SF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  X1 IS EXTERNAL.
           05 LN1 PIC 99.
           05 LN2 PIC 99.
       PROCEDURE DIVISION.
       P.
           MOVE 10 TO LN1
           CALL "P5638L3S"
           DISPLAY "DONE"
           EXIT PROGRAM.
       END PROGRAM MP5638L3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5638L3S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5638l3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LINAGE IS LN1 LINES WITH FOOTING AT 8.
       01  SF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  X1 IS EXTERNAL.
           05 LN1 PIC 99.
           05 LN2 PIC 99.
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM.
       END PROGRAM P5638L3S.
      *>--- test
      *> id: pb5638-external-linage-data-names-differ
      *> rules: [1985-GR-VII.3.7.4-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5638 (its sweep). §1985:VII.3.7.4 GR11: the entries
      *> of an external file connector "must have: c. The same
      *> corresponding external data items referenced by data-name-1,
      *> data-name-2, data-name-3, and data-name-4." Both entries write
      *> LINAGE IS data-name-1 LINES, one naming LN1 and the other LN2:
      *> two items of the one external record X1, at character
      *> positions 1 and 3, so not the same external data item: refused
      *> (COBOL6847). Before the fix a data-name operand was undecided
      *> at compile time and this compiled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5638L2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5638l2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LINAGE IS LN1 LINES.
       01  SF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  X1 IS EXTERNAL.
           05 LN1 PIC 99.
           05 LN2 PIC 99.
       PROCEDURE DIVISION.
       P.
           CALL "P5638L2S"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5638L2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5638L2S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5638l2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LINAGE IS LN2 LINES.
       01  SF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  X1 IS EXTERNAL.
           05 LN1 PIC 99.
           05 LN2 PIC 99.
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM.
       END PROGRAM P5638L2S.
      *>--- test
      *> id: pb5638-external-linage-one-describer
      *> rules: [1985-GR-VII.3.7.4-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5638. §1985:VII.3.7.4 GR11: the file description
      *> entries associated with an external file connector "must have:
      *> a. A LINAGE clause, if any file description entry has a LINAGE
      *> clause." The first describer writes none and the second writes
      *> LINAGE IS 10 LINES: refused (COBOL6847, at the first entry,
      *> though the entry that writes the clause comes after it). Before
      *> the fix an entry with no LINAGE was skipped, so this compiled
      *> and one program paged the file the other saw as unformatted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5638L1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5638l1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           CALL "P5638L1S"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5638L1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5638L1S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5638l1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           LINAGE IS 10 LINES.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM.
       END PROGRAM P5638L1S.
      *>--- test
      *> id: pb5982-external-linage-not-external
      *> rules: [1985-GR-VII.3.7.4-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5982. §1985:VII.3.7.4 GR11c: the entries of an external
      *> file connector must have "The same corresponding external data
      *> items referenced by data-name-1, data-name-2, data-name-3, and
      *> data-name-4", so a LINAGE data-name of an external file names
      *> an external data item. LN here is a plain WORKING-STORAGE item,
      *> so the entry is refused (COBOL1624), as the PADDING CHARACTER
      *> item is (§1985:VII.2.7.4 GR6). The legal side is
      *> pb5638-external-linage-agree, whose item is external.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5982L1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "p5982l1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE IS EXTERNAL
           LINAGE IS LN LINES.
       01  PR PIC X(20).
       WORKING-STORAGE SECTION.
       01  LN PIC 99 VALUE 10.
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT PFILE
           MOVE "HELLO" TO PR
           WRITE PR
           CLOSE PFILE
           DISPLAY "DONE"
           STOP RUN.
      *>--- test
      *> id: pb5982-external-linage-two-programs-not-external
      *> rules: [1985-GR-VII.3.7.4-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5982. §1985:VII.3.7.4 GR11c: two programs describe one
      *> external file connector and each names a different plain
      *> WORKING-STORAGE item (LN, LM) as its LINAGE data-name-1. Neither
      *> is an external data item, so the same corresponding external
      *> data item cannot be referenced by both: each entry is refused
      *> (COBOL1624).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5982L2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "p5982l2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE IS EXTERNAL
           LINAGE IS LN LINES.
       01  PR PIC X(20).
       WORKING-STORAGE SECTION.
       01  LN PIC 99 VALUE 10.
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT PFILE
           MOVE "HELLO" TO PR
           WRITE PR
           CALL "P5982L2S"
           CLOSE PFILE
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5982L2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5982L2S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "p5982l2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE IS EXTERNAL
           LINAGE IS LM LINES.
       01  PR PIC X(20).
       WORKING-STORAGE SECTION.
       01  LM PIC 99 VALUE 20.
       PROCEDURE DIVISION.
       P.
           MOVE "WORLD" TO PR
           WRITE PR
           EXIT PROGRAM.
       END PROGRAM P5982L2S.
      *>--- test
      *> id: 1985-GR-VII_3_7_4-2
      *> rules: [1985-GR-VII.3.7.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.7.4 GR2 (THE LINAGE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRTOUT
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 2 LINES.
       01  PRT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           MOVE "LINE ONE" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP-1"
               NOT AT END-OF-PAGE DISPLAY "NOEOP-1"
           END-WRITE.
           MOVE "LINE TWO" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP-2"
               NOT AT END-OF-PAGE DISPLAY "NOEOP-2"
           END-WRITE.
           CLOSE PRT-FILE.
           EXIT PROGRAM.
       END PROGRAM LINTEST.
      *>--- test
      *> id: pb5361-linage-sum-counter-85
      *> rules: [1985-SR-VII.3.7.3-1]
      *>---
      *> kb/Work PB5361. §1985:VII.3.7.3 SR1 (cite.py: OK): "Data-name-1,
      *> data-name-2, data-name-3, data-name-4 must reference elementary
      *> unsigned numeric integer data items." At COBOL-85 a sum counter
      *> is a data-name wherever it is written (§1985:XIII.3.9.3 SR10d:
      *> "Data-name-1 may be referenced only if the entry defines a sum
      *> counter" limits WHICH entry, not WHERE), and the counter KTOT
      *> is "A signed numeric data item" (the 1985 glossary, Sum
      *> Counter), so LINAGE IS KTOT breaks SR1. The
      *> refusal must name the 1985 rule, never the 2023 section rule
      *> (§2023:13.8.6.2.3), which COBOL-85 does not have. A refusal at
      *> 85: a compiler that accepts the LINAGE operand fails, and one
      *> that cites 13.8.6.2.3 or the 2023 clause fails the expect text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5361A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "pb5361a.txt".
           SELECT PFILE ASSIGN TO "pb5361ap.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       FD  PFILE LINAGE IS KTOT LINES.
       01  PREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-V PIC 9 VALUE 2.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE W-V.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  KTOT COLUMN 1 PIC 9(3) SUM W-V.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
