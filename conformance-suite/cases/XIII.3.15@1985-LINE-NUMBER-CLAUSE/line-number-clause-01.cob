      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_15_2
      *> rules: [1985-FMT-XIII.3.15.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.15.2 (THE LINE NUMBER CLAUSE). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DETAIL-LINE TYPE IS DETAIL
           LINE PLUS 1 ON NEXT PAGE.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETAIL-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIII_3_15_4-1
      *> rules: [1985-GR-XIII.3.15.4-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.15.4 GR1 (THE LINE NUMBER CLAUSE). A refusal: the
      *> rule forbids line 14 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2247 there; a compiler that accepts it
      *> fails. Placed from written and run by the triage of the drafts
      *> that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: w85_pb1247_line_placement_unpaged_85
      *> rules: [1985-GR-XIII.3.15.4-2, 1985-GR-XIII.3.5.6-6]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb1247_line_placement_unpaged_85, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:XIII.3.15.4 GR2 "The report writer control system
      *>     (RWCS) effects the vertical positioning specified by
      *>     a LINE"
      *>   §1985:XIII.3.5.6 GR6 "At the time each print line is
      *>     presented, the value of LINE-COUNTER represents the"
      *> kb/Work PB1247 - run-time line placement: a relative line with an
      *> integer-2 of zero OVERWRITES the preceding line, and a report
      *> NOT divided into pages places its report heading and report
      *> footing at LINE-COUNTER + integer-2.
      *>
      *> "Each report group shall be described such that, when it is
      *> printed, no lines or groups of lines overlap each other, except
      *> that the non-space characters of a relative line specified with
      *> an integer-2 of zero will overwrite the corresponding characters
      *> of the preceding line."
      *>   cite.py: OK  §2023:13.18.35.4 GR3  (General rules)
      *> "If the first LINE NUMBER clause of the report group is relative
      *> and the report is not divided into pages, the report group's
      *> first line number is obtained by adding integer-2 to the current
      *> value of the report's LINE-COUNTER."
      *>   cite.py: OK  §2023:13.18.35.4 GR5 5. c)  (General rules)
      *> "The report's LINE-COUNTER identifier contains the line number
      *> within the page of the most recent line to have been printed."
      *>   cite.py: OK  §2023:13.18.35.4 GR1  (General rules)
      *>
      *> DERIVATION (RD with no PAGE clause - one page of indefinite
      *> length; LINE-COUNTER 0 after INITIATE):
      *>   RH LINE PLUS 3              -> 0 + 3 = line 3  "RHEAD"
      *>   DET (x2): LINE PLUS 1 "ABC" in column 1, then LINE PLUS 0
      *>     "XYZ" in column 5 - the same line, the two merged:
      *>                               -> lines 4 and 5  "ABC XYZ"
      *>   RF LINE PLUS 2              -> 5 + 2 = line 7  "RFOOT"
      *>   Lines 1, 2 and 6 are blank. LINE-COUNTER after the first
      *>   GENERATE is 4 (the line the LINE PLUS 0 overwrote).
      *> Fails if the zero advance is forced to one line ("    XYZ" on a
      *> line of its own, and every later line one lower), or if the
      *> unpaged RH / RF take the paged formulas (the defect: RHEAD on
      *> line 2, HEADING + integer-2 - 1; RFOOT pushed below the body).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1247L85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1247l.txt".
           SELECT CHK ASSIGN TO "pb1247l.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(10) VALUE SPACES.
       01  WS-LC-E PIC Z9.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-1.
       01  RH-1 TYPE RH LINE PLUS 3.
           02  COLUMN 1 PIC X(5) VALUE "RHEAD".
       01  DET-1 TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "ABC".
           02  LINE PLUS 0.
               03  COLUMN 5 PIC X(3) VALUE "XYZ".
       01  RF-1 TYPE RF LINE PLUS 2.
           02  COLUMN 1 PIC X(5) VALUE "RFOOT".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           MOVE WS-LN TO WS-LN-E
           DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:7) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1247L85.
      *>--- test
      *> id: g85_f29_02
      *> rules: [1985-GR-XIII.3.15.4-3, 1985-GR-XIII.3.15.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.15.4 GR3 - "An absolute line number specifies
      *> the line number on which the print line is presented."
      *> §1985:XIII.3.15.4 GR4 - a relative LINE NUMBER clause that is
      *> not the first in its group adds integer-2 to the line of the
      *> previous print line; "If integer-2 is zero, the line will be
      *> printed on the same line as the previous print line"; a first
      *> relative clause is placed by the presentation rules tables.
      *> PAGE LIMIT 30, HEADING 1, FIRST DETAIL 4, LAST DETAIL 20,
      *> FOOTING 25 (§1985:XIII.3.8.4 GR1). LINE-COUNTER starts at 0
      *> (§1985:XIII.4.4.4 GR1b).
      *> DERIVATION.
      *>  GENERATE DE-R (first clause relative, PLUS 3): no body group
      *>   on the page and LINE-COUNTER 0 < FIRST DETAIL 4, so line 4
      *>   (§1985:XIII.3.10.8 GR4b, third paragraph). LC = 4 (GR6d).
      *>  GENERATE DE-A: LC 4 < 5 (fit test 3a); GR3 puts ABS5 on 5
      *>   and ABS8 on 8; GR4: PLUS 2 -> 8 + 2 = 10 (REL2); PLUS 0 ->
      *>   SAME on line 10 too, at column 20. LC = 10.
      *>  GENERATE DE-R: a body group is on the page, LC 10 >= 4, so
      *>   10 + 3 = 13 (GR4b, second paragraph). LC = 13.
      *> The read-back shows every non-blank physical line with its
      *> number; a form feed is skipped (its use is not stated).
      *> Each leg fails if an absolute line is taken as relative, a
      *> PLUS 0 line advances, or a first relative line ignores the
      *> FIRST DETAIL line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2902.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85f2902.txt".
           SELECT CHK ASSIGN TO "g85f2902.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       FD  CHK.
       01  CHK-REC         PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-I            PIC 99    VALUE 0.
       01  WS-LN           PIC 99    VALUE 0.
       01  WS-LC           PIC 99    VALUE 0.
       01  WS-LINE         PIC X(30) VALUE SPACES.
       01  WS-LC-E PIC Z9.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 20 FOOTING 25.
       01  DE-R TYPE DE LINE NUMBER IS PLUS 3.
           02  COLUMN 1 PIC X(2) VALUE "R3".
       01  DE-A TYPE DE.
           02  LINE NUMBER IS 5.
               03  COLUMN 1 PIC X(4) VALUE "ABS5".
           02  LINE 8.
               03  COLUMN 1 PIC X(4) VALUE "ABS8".
           02  LINE PLUS 2.
               03  COLUMN 1 PIC X(4) VALUE "REL2".
           02  LINE PLUS 0.
               03  COLUMN 20 PIC X(4) VALUE "SAME".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DE-R.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE DE-A.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           GENERATE DE-R.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LC " WS-LC-E.
           TERMINATE RPT.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:23) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85F2902.
      *>--- test
      *> id: g85_bf36_07
      *> rules: [1985-GR-XIII.3.15.4-5]
      *> accept: [85]
      *>---
      *  §1985:XIII.3.15.4 GR5 - "The NEXT PAGE phrase specifies that
      *    the report group is to be presented beginning on the
      *    indicated line number on a new page", for a body group (fit
      *    test §1985:XIII.3.10.8 GR3 c: a body group already on the
      *    page -> page advance) and for a report footing
      *    (§1985:XIII.3.10.10 GR3 c: "presented on a page on which no
      *    other report group has been presented").
      *  PAGE LIMIT 12 HEADING 1 FD 3 LD 9 FOOTING 10; PH LINE 1, PF
      *  LINE 11, DE-A LINE PLUS 1, DE-N LINE 6 ON NEXT PAGE + LINE PLUS
      *  1, RF LINE 4 ON NEXT PAGE.
      *   G1 DE-A: page 1, LC 1 < 3 -> line 3; LC 3.
      *   G2 DE-N: new page: PF1 at 11, PH2 at 1, then lines 6, 7; LC 7.
      *   G3 DE-A: 7 + 1 = 8 <= 9 -> line 8; LC 8.
      *   TERMINATE: PF2 at 11 (last group of page 2, §1985:XIII.3.20.4
      *     GR7); the RF on page 3 at line 4, with no page heading or
      *     page footing on that page (§1985:XIII.3.20.4 GR3, GR7).
      *  FAILS IF NEXT PAGE does not begin a new page, or the group is
      *  not at its integer line there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3607.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf3607.txt".
           SELECT CHK ASSIGN TO "g85bf3607.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-N.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-G    PIC 9     VALUE 0.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-G-E PIC X.
       01  WS-LC-E PIC Z9.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-N PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 9 FOOTING 10.
       01  PH-N TYPE PH LINE 1.
           02  COLUMN 1 PIC XX VALUE "PH".
           02  COLUMN 3 PIC 9 SOURCE PAGE-COUNTER.
       01  DE-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
           02  COLUMN 2 PIC 9 SOURCE WS-G.
       01  DE-N TYPE DE.
           02  LINE 6 ON NEXT PAGE.
               03  COLUMN 1 PIC X VALUE "N".
               03  COLUMN 2 PIC 9 SOURCE WS-G.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "n".
               03  COLUMN 2 PIC 9 SOURCE WS-G.
       01  PF-N TYPE PF LINE 11.
           02  COLUMN 1 PIC XX VALUE "PF".
           02  COLUMN 3 PIC 9 SOURCE PAGE-COUNTER.
       01  RF-N TYPE RF LINE 4 ON NEXT PAGE.
           02  COLUMN 1 PIC XX VALUE "RF".
           02  COLUMN 3 PIC 9 SOURCE PAGE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-1.
           OPEN OUTPUT PRT.
           INITIATE R-N.
           MOVE 1 TO WS-G.
           GENERATE DE-A.
           PERFORM SHOW-LC.
           MOVE 2 TO WS-G.
           GENERATE DE-N.
           PERFORM SHOW-LC.
           MOVE 3 TO WS-G.
           GENERATE DE-A.
           PERFORM SHOW-LC.
           TERMINATE R-N.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       SHOW-LC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-G TO WS-G-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G" WS-G-E " LINE-COUNTER " WS-LC-E.
       READ-BACK.
           MOVE "N" TO WS-EOF.
           MOVE 0 TO WS-LN.
           MOVE 0 TO WS-I.
           MOVE 1 TO WS-PG.
           MOVE SPACES TO WS-LINE.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-FF
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   ADD 1 TO WS-PG
                   MOVE 0 TO WS-LN
               ELSE
                   IF CHK-REC NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-PG TO WS-PG-E
               MOVE WS-LN TO WS-LN-E
               DISPLAY "PAGE " WS-PG-E " LINE " WS-LN-E " ["
                   WS-LINE(1:4)
                   "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85BF3607.
      *>--- test
      *> id: 1985-SR-XIII_3_15_3-1
      *> rules: [1985-SR-XIII.3.15.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.15.3 SR1 (THE LINE NUMBER CLAUSE). A refusal: the
      *> rule forbids line 17 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2199 there; a compiler that accepts it
      *> fails. Placed from written and run by the triage of the drafts
      *> that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LNTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO PRINTER.
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  RPT-FILE
001000     REPORT IS RPT.
001100 REPORT SECTION.
001200 RD  RPT
001300     PAGE LIMIT IS 60 LINES
001400     HEADING 1
001500     FIRST DETAIL 5
001600     LAST DETAIL 50.
001700 01  DET-LINE TYPE IS DETAIL LINE NUMBER IS 55.
001800     05  COLUMN 1 PIC X(5) VALUE "HELLO".
001900 PROCEDURE DIVISION.
002000 MAIN-PARA.
002100     OPEN OUTPUT RPT-FILE.
002200     INITIATE RPT.
002300     GENERATE DET-LINE.
002400     TERMINATE RPT.
002500     CLOSE RPT-FILE.
002600     STOP RUN.
      *>--- test
      *> id: pb5252_line_plus_1000_refused_at_85
      *> rules: [1985-SR-XIII.3.15.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5252. §1985:XIII.3.15.3 SR1: "Integer-1 and
      *> integer-2 must not exceed three significant digits in length."
      *> LINE NUMBER IS PLUS 1000 has four, so it is refused at 85
      *> (COBOL2199, line 25), though the report is not divided into
      *> pages. From COBOL-2002 the bound is 9999 for such a report
      *> (§2023:13.18.35.3 SR3) and the program is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5252B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5252BR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1000
               NEXT GROUP PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5252_line_and_next_group_three_digits
      *> rules: [1985-SR-XIII.3.15.3-1, 1985-SR-XIII.3.16.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5252. §1985:XIII.3.15.3 SR1 (LINE NUMBER) and
      *> §1985:XIII.3.16.3 SR2 (NEXT GROUP): "Integer-1 and integer-2
      *> must not exceed three significant digits in length." A leading
      *> zero is not significant, so PLUS 0999 in both clauses of this
      *> unpaged report is legal at 85 and the program runs; PLUS 1000
      *> is the refusal of pb5252_line_plus_1000_refused_at_85 and
      *> pb5252_next_group_plus_1000_refused_at_85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5252A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5252AR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 0999
               NEXT GROUP PLUS 0999.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB5252A.
      *>--- test
      *> id: 1985-SR-XIII_3_15_3-3
      *> rules: [1985-SR-XIII.3.15.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.15.3 SR3 (THE LINE NUMBER CLAUSE). A refusal: the
      *> rule forbids line 19 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2199 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL.
           05  LINE NUMBER IS 5.
               10  COLUMN 1 PIC X(5) VALUE "FIRST".
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN 1 PIC X(6) VALUE "SECOND".
           05  LINE NUMBER IS 9.
               10  COLUMN 1 PIC X(5) VALUE "THIRD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_15_3-4
      *> rules: [1985-SR-XIII.3.15.3-4]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.15.3 SR4 (THE LINE NUMBER CLAUSE). A refusal: the
      *> rule forbids line 17 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2199 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DTL TYPE IS DETAIL.
           05  LINE NUMBER IS 5.
               10  COLUMN 1 PIC X(3) VALUE "AAA".
           05  LINE NUMBER IS 3.
               10  COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_f30_03
      *> rules: [1985-SR-XIII.3.15.3-5, 1985-GR-XIII.3.15.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.15.3 SR5 - with the PAGE clause omitted, relative
      *> LINE NUMBER clauses are the form permitted in every group;
      *> §1985:XIII.3.15.4 GR4 - a later relative line is the previous
      *> line plus integer-2.
      * RD R1 has no PAGE clause.  Every LINE NUMBER clause is relative:
      * the detail DE has LINE PLUS 1 ("L1") and LINE PLUS 2 ("L2"),
      * the report footing RF has LINE PLUS 1 ("RF").
      * DERIVATION (presentation rules 3.10.8 and 3.10.10, the PAGE
      * clause omitted columns): INITIATE sets LINE-COUNTER 0 and
      * PAGE-COUNTER 1 (3.5.6 rule 4, 3.5.5 rule 4).  GENERATE 1: body
      * rule 4d, first line 0+1 = 1, GR4 second line 1+2 = 3, rule 6d
      * LINE-COUNTER 3.  GENERATE 2: lines 4 and 6, LINE-COUNTER 6.
      * TERMINATE: RF rule 3d, line 6+1 = 7, rule 4a LINE-COUNTER 7.
      * No page advance occurs, so PAGE-COUNTER stays 1.
      * Printed lines in order: L1 L2 L1 L2 RF.
      * A leg fails if a relative clause is refused without a PAGE
      * clause, or a line is placed at the wrong number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3003.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F3003.RPT".
           SELECT CHK ASSIGN TO "G85F3003.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-PC   PIC 9     VALUE 0.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-PC-E PIC X.
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1.
       01  DTL TYPE DETAIL.
           02  LINE NUMBER IS PLUS 1.
               03  COLUMN 1 PIC XX VALUE "L1".
           02  LINE NUMBER IS PLUS 2.
               03  COLUMN 1 PIC XX VALUE "L2".
       01  RFG TYPE REPORT FOOTING LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "RF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DTL.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G1 PC " WS-PC-E " LC " WS-LC-E.
           GENERATE DTL.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G2 PC " WS-PC-E " LC " WS-LC-E.
           TERMINATE R1.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "T  PC " WS-PC-E " LC " WS-LC-E.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:2) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G85F3003.
      *>--- test
      *> id: g85_f30_04
      *> rules: [1985-SR-XIII.3.15.3-6, 1985-GR-XIII.3.15.4-5]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.15.3 SR6 - one NEXT PAGE phrase, in the first
      *> LINE NUMBER clause of the group, is the permitted form;
      *> §1985:XIII.3.15.4 GR5 - the group is presented beginning on the
      *> indicated line number on a new page.
      * PAGE LIMIT 20 HEADING 1 FIRST DETAIL 3 LAST DETAIL 15
      * FOOTING 18.
      * Detail DE: LINE 4 ON NEXT PAGE ("N1"), LINE 5 ("N2"), LINE
      * PLUS 1 ("N3"): the 'NP R' sequence of 3.10.3, no NEXT GROUP.
      * DERIVATION (body table 3: fit test 3c, first line 4a, final 6d):
      * INITIATE: PAGE-COUNTER 1, LINE-COUNTER 0.  GENERATE 1: no body
      * group yet on the page and no saved next group integer, so it is
      * presented on this page at lines 4, 5, 6 (GR4); LINE-COUNTER 6.
      * GENERATE 2: a body group is on the page, so 3c advances the
      * page (PAGE-COUNTER 2, LINE-COUNTER 0, 3.5.5 rule 5 and 3.5.6
      * rule 4) and presents it at lines 4, 5, 6; LINE-COUNTER 6.
      * A leg fails if the form is refused, or the second GENERATE does
      * not start a new page at line 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3004.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F3004.RPT".
           SELECT CHK ASSIGN TO "G85F3004.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-PC   PIC 9     VALUE 0.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-PC-E PIC X.
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  DTL TYPE DETAIL.
           02  LINE NUMBER IS 4 ON NEXT PAGE.
               03  COLUMN 1 PIC XX VALUE "N1".
           02  LINE NUMBER IS 5.
               03  COLUMN 1 PIC XX VALUE "N2".
           02  LINE NUMBER IS PLUS 1.
               03  COLUMN 1 PIC XX VALUE "N3".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DTL.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G1 PC " WS-PC-E " LC " WS-LC-E.
           GENERATE DTL.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G2 PC " WS-PC-E " LC " WS-LC-E.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:2) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G85F3004.
