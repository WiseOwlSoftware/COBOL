      *>--- conformance-case
      *> id: pb523_linage_margins_on_the_medium_85
      *> rules: [GR-13.18.34.4-1, GR-13.18.34.4-4, GR-13.18.34.4-5,
      *>    GR-13.18.34.4-8, GR-14.9.27.4-18, GR-14.9.51.4-26,
      *>    DOC-A.1-130, 2014-DOC-A.4.10-10, 2014-GR-13.18.34.3-4,
      *>    2014-GR-13.18.34.3-5, 2014-GR-13.18.34.3-8,
      *>    2014-GR-14.9.47.3-23, 2014-FMT-13.18.34.1,
      *>    2014-DOC-A.1-119, 2002-GR-13.16.32.3-4,
      *>    2002-GR-13.16.32.3-5, 2002-GR-13.16.32.3-1,
      *>    2002-FMT-13.16.32.1]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-37, A.3-37-line, A.4.11]
      *> source-format: fixed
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
      *> THE 2002 OUTPUT. The LINAGE values are literals greater than
      *> zero, so the 2002 change to OPEN OUTPUT with invalid LINAGE
      *> values (§2002:13.16.32.3 GR6) does not reach it, and no
      *> END-OF-PAGE phrase is written, so F.1 item 30 does not
      *> either. The 2002 expected output is therefore the 1985 one.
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
           STOP RUN.
