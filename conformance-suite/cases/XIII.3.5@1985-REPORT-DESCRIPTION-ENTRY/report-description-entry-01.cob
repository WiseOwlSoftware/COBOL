      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_5_2
      *> rules: [1985-FMT-XIII.3.5.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.5.2 (THE REPORT DESCRIPTION ENTRY). A refusal: the
      *> rule forbids line 14 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2421 there; a compiler that accepts it
      *> fails. Placed from written and run by the triage of the drafts
      *> that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  CTL-A PIC X VALUE "A".
       REPORT SECTION.
       RD  RPT-1 CONTROLS ARE CTL-A FINAL.
       01  DTL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X SOURCE CTL-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT-1.
           GENERATE DTL-LINE.
           TERMINATE RPT-1.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf35_07
      *> rules: [1985-GR-XIII.3.5.5-4, 1985-GR-XIII.3.5.5-5]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.5.5 GR4 - INITIATE sets PAGE-COUNTER to one; GR5
      *> - PAGE-COUNTER is incremented by one at each page advance.
      *> Pinned by "R1 PAGE-COUNTER AFTER INITIATE 01" (both times: the
      *> second INITIATE follows a MOVE 7 TO PAGE-COUNTER, which
      *> §1985:XIII.3.5.5 SR6 allows, and a TERMINATE, §1985:XIII.4.4.4
      *> GR3), by "AFTER TERMINATE 02" (one advance in R1), and by the
      *> page heading and page footing lines of the read-back, which
      *> SOURCE PAGE-COUNTER: R1 page 1 shows 1 and page 2 shows 2; R2
      *> shows 2 on page 2 and 3 on its report-footing page 3. The
      *> second INITIATE R1 is followed by TERMINATE R1 with no
      *> GENERATE, which produces no report group (§1985:XIII.4.7.4
      *> GR2): R1's file keeps the first run's lines.
      *>
      *> The report layout and its derivation are those of g85_bf35_05
      *> (§1985:XIII.3.20.4 GR2, GR3, GR7; PAGE LIMIT 10 HEADING 1
      *> FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7): R1 advances once
      *> (fifth detail), R2 twice (the report heading alone on page 1,
      *> §1985:XIII.3.10.6 GR4 c; the report footing alone on page 3,
      *> §1985:XIII.3.10.10 GR3c.
      *>
      *> Fails if INITIATE leaves PAGE-COUNTER at 0 or at the moved 7,
      *> if the first page is counted as an advance (page 1 showing 2),
      *> or if a page advance does not add one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3507.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "g85bf3507-1.txt".
           SELECT PRT2 ASSIGN TO "g85bf3507-2.txt".
           SELECT CHK1 ASSIGN TO "g85bf3507-1.txt".
           SELECT CHK2 ASSIGN TO "g85bf3507-2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       FD  CHK1.
       01  CHK1-REC      PIC X.
       FD  CHK2.
       01  CHK2-REC      PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-B            PIC X.
       01  WS-I            PIC 99    VALUE 0.
       01  WS-E            PIC 99    VALUE 0.
       01  WS-P            PIC 9     VALUE 1.
       01  WS-L            PIC 99    VALUE 1.
       01  WS-TAG          PIC X     VALUE SPACE.
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  WS-N            PIC 9     VALUE 0.
       01  WS-PC           PIC 99    VALUE 0.
       01  WS-PC-E PIC Z9.
       01  WS-P-E PIC X.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  RH1 TYPE REPORT HEADING LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "RH".
       01  TYPE PAGE HEADING LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "PH ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  D-1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE ".
           02  COLUMN 4 PIC 9 SOURCE WS-N.
       01  TYPE PAGE FOOTING LINE 9.
           02  COLUMN 1 PIC X(3) VALUE "PF ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  TYPE REPORT FOOTING LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "RF ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       RD  R2 PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  TYPE REPORT HEADING LINE 1 NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC X(2) VALUE "RH".
       01  TYPE PAGE HEADING LINE 1.
           02  COLUMN 1 PIC X(3) VALUE "PH ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  D-2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE ".
           02  COLUMN 4 PIC 9 SOURCE WS-N.
       01  TYPE PAGE FOOTING LINE 9.
           02  COLUMN 1 PIC X(3) VALUE "PF ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  TYPE REPORT FOOTING LINE 2 ON NEXT PAGE.
           02  COLUMN 1 PIC X(3) VALUE "RF ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH1 SECTION.
           USE BEFORE REPORTING RH1.
       U-RH1-P.
           DISPLAY "RH USE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT1 PRT2.
           INITIATE R1 R2.
           MOVE PAGE-COUNTER IN R1 TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           DISPLAY "R1 PAGE-COUNTER AFTER INITIATE " WS-PC-E.
           MOVE 1 TO WS-N.
           GENERATE D-1.
           DISPLAY "AFTER GENERATE 1".
           PERFORM 5 TIMES
               ADD 1 TO WS-N
               GENERATE D-1
           END-PERFORM.
           MOVE 1 TO WS-N.
           GENERATE D-2.
           TERMINATE R1 R2.
           MOVE PAGE-COUNTER IN R1 TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           DISPLAY "R1 PAGE-COUNTER AFTER TERMINATE " WS-PC-E.
           MOVE 7 TO PAGE-COUNTER IN R1.
           MOVE PAGE-COUNTER IN R1 TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           DISPLAY "R1 PAGE-COUNTER MOVED " WS-PC-E.
           INITIATE R1.
           MOVE PAGE-COUNTER IN R1 TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           DISPLAY "R1 PAGE-COUNTER AFTER INITIATE " WS-PC-E.
           TERMINATE R1.
           CLOSE PRT1 PRT2.
           PERFORM READ-1.
           PERFORM READ-2.
           EXIT PROGRAM.
       READ-1.
           MOVE "1" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHK1.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK1-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK1.
           PERFORM SHOW-LINE.
       READ-2.
           MOVE "2" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHK2.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK2-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK2.
           PERFORM SHOW-LINE.
       RESET-RB.
           MOVE "N" TO WS-EOF.
           MOVE 1 TO WS-P.
           MOVE 1 TO WS-L.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
           MOVE SPACES TO WS-LINE.
       TAKE-BYTE.
           IF WS-B = SYM-LF
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF WS-B = SYM-FF
                   PERFORM SHOW-LINE
                   ADD 1 TO WS-P
                   MOVE 1 TO WS-L
               ELSE
                   IF WS-B NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE WS-B TO WS-LINE (WS-I:1)
                       IF WS-B NOT = SPACE
                           MOVE WS-I TO WS-E
                       END-IF
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               MOVE WS-P TO WS-P-E
               MOVE WS-L TO WS-L-E
               DISPLAY WS-TAG " P" WS-P-E " L" WS-L-E " "
                   WS-LINE (1:WS-E)
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
       END PROGRAM G85BF3507.
      *>--- test
      *> id: g85_bf36_06
      *> rules: [1985-GR-XIII.3.5.6-4]
      *> accept: [85]
      *>---
      *  §1985:XIII.3.5.6 GR4 - "Execution of an INITIATE statement
      *    causes the report writer control system to set the
      *    LINE-COUNTER of the referenced report to zero. The report
      *    writer control system also automatically resets LINE-COUNTER
      *    to zero each time it executes a page advance."
      *  R-X PAGE LIMIT 24 HEADING 1 FD 3 LD 15 FOOTING 18; PH LINE 1;
      *  DE-X LINE PLUS 1 NEXT GROUP NEXT PAGE; PF LINE 20. R-Y unpaged,
      *  DE-Y LINE PLUS 2.
      *   INITIATE R-X R-Y: both 00.
      *   GENERATE DE-X: BEFORE PH 00 (first page); DE-X line 3, NEXT
      *     PAGE -> LC 18 (§1985:XIII.3.10.8 GR6c.
      *   GENERATE DE-Y: 0 + 2 = 2.
      *   GENERATE DE-X: 18 + 1 > 15 -> page advance: BEFORE PF 18; PF
      *     at 20; the advance zeroes LC, so BEFORE PH shows 00, not 20;
      *     DE-X again -> LC 18.
      *   TERMINATE: the last page's footing (§1985:XIII.3.20.4 GR7):
      *     BEFORE PF 18; PF at 20 has no NEXT GROUP, so LC 20
      *     (§1985:XIII.3.10.9 GR5c.
      *   INITIATE R-X R-Y again (allowed after TERMINATE,
      *     §1985:XIII.4.4.4 GR3): both 00 again, R-X from 20, R-Y from
      *     2.
      *   GENERATE DE-Y: 0 + 2 = 2 (4 had the counter not been reset).
      *   TERMINATE: R-X had no GENERATE, so nothing is produced for it
      *     (§1985:XIII.4.7.4 GR2).
      *  FAILS IF INITIATE or a page advance leaves LINE-COUNTER as it
      *  was. The first INITIATE line cannot fail (the counters start
      *  at zero); the legs that can are the second INITIATE and the
      *  page-2 BEFORE PH 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3606.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PX ASSIGN TO "g85bf3606x.txt".
           SELECT PY ASSIGN TO "g85bf3606y.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PX REPORT IS R-X.
       FD  PY REPORT IS R-Y.
       WORKING-STORAGE SECTION.
       01  WS-LX   PIC 99    VALUE 99.
       01  WS-LY   PIC 99    VALUE 99.
       01  WS-LX-E PIC Z9.
       01  WS-LY-E PIC Z9.
       REPORT SECTION.
       RD  R-X PAGE LIMIT 24 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 15 FOOTING 18.
       01  PH-X TYPE PH LINE 1.
           02  COLUMN 1 PIC XX VALUE "PH".
       01  DE-X TYPE DE LINE PLUS 1 NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC XX VALUE "DX".
       01  PF-X TYPE PF LINE 20.
           02  COLUMN 1 PIC XX VALUE "PF".
       RD  R-Y.
       01  DE-Y TYPE DE LINE PLUS 2.
           02  COLUMN 1 PIC XX VALUE "DY".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DPH SECTION.
           USE BEFORE REPORTING PH-X.
       DPH-1.
           MOVE LINE-COUNTER OF R-X TO WS-LX.
           MOVE WS-LX TO WS-LX-E
           DISPLAY "BEFORE PH-X LINE-COUNTER " WS-LX-E.
       DPF SECTION.
           USE BEFORE REPORTING PF-X.
       DPF-1.
           MOVE LINE-COUNTER OF R-X TO WS-LX.
           MOVE WS-LX TO WS-LX-E
           DISPLAY "BEFORE PF-X LINE-COUNTER " WS-LX-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           OPEN OUTPUT PX PY.
           INITIATE R-X R-Y.
           PERFORM SHOW-BOTH.
           GENERATE DE-X.
           MOVE LINE-COUNTER OF R-X TO WS-LX.
           MOVE WS-LX TO WS-LX-E
           DISPLAY "AFTER DE-X LINE-COUNTER " WS-LX-E.
           GENERATE DE-Y.
           MOVE LINE-COUNTER OF R-Y TO WS-LY.
           MOVE WS-LY TO WS-LY-E
           DISPLAY "AFTER DE-Y LINE-COUNTER " WS-LY-E.
           GENERATE DE-X.
           MOVE LINE-COUNTER OF R-X TO WS-LX.
           MOVE WS-LX TO WS-LX-E
           DISPLAY "AFTER DE-X LINE-COUNTER " WS-LX-E.
           TERMINATE R-X R-Y.
           INITIATE R-X R-Y.
           PERFORM SHOW-BOTH.
           GENERATE DE-Y.
           MOVE LINE-COUNTER OF R-Y TO WS-LY.
           MOVE WS-LY TO WS-LY-E
           DISPLAY "AFTER DE-Y LINE-COUNTER " WS-LY-E.
           TERMINATE R-X R-Y.
           CLOSE PX PY.
           EXIT PROGRAM.
       SHOW-BOTH.
           MOVE LINE-COUNTER OF R-X TO WS-LX.
           MOVE LINE-COUNTER OF R-Y TO WS-LY.
           MOVE WS-LX TO WS-LX-E
           MOVE WS-LY TO WS-LY-E
           DISPLAY "AFTER INITIATE R-X " WS-LX-E " R-Y " WS-LY-E.
       END PROGRAM G85BF3606.
      *>--- test
      *> id: 1985-SR-XIII_3_5_3-3
      *> rules: [1985-SR-XIII.3.5.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.5.3 SR3 (THE REPORT DESCRIPTION ENTRY). A refusal:
      *> the rule forbids line 23 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL5506 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 9(4).
       REPORT SECTION.
       RD  RPT-1
           PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT-1.
           GENERATE DETAIL-LINE.
           MOVE PAGE-COUNTER OF RPT-1 OF RPT-FILE TO WS-PC.
           TERMINATE RPT-1.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_5_5-6
      *> rules: [1985-SR-XIII.3.5.5-6]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.5.5 SR6 (THE REPORT DESCRIPTION ENTRY). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 99.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  RPT1
           PAGE LIMIT IS 60 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT1.
           MOVE 5 TO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           DISPLAY WS-PC-E.
           TERMINATE RPT1.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM PCTEST.
      *>--- test
      *> id: 1985-SR-XIII_3_5_6-2
      *> rules: [1985-SR-XIII.3.5.6-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.5.6 SR2 (THE REPORT DESCRIPTION ENTRY). A refusal:
      *> the rule forbids line 23 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL2197 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       77  WS-N PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DTL TYPE IS DETAIL.
           02  LINE NUMBER IS PLUS 1.
               03  COLUMN NUMBER IS 1 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 5 TO LINE-COUNTER.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_f28_04
      *> rules: [1985-SR-XIII.3.5.6-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.5.6 SR2 - LINE-COUNTER in a SOURCE clause of the
      *> Report Section, and in Procedure Division contexts that admit a
      *> data item with an integral value. cite.py --check
      *> "§1985:XIII.3.5.6 SR2" "In the Procedure Division, LINE-COUNTER
      *> may be used in any context in which a data item with an integral
      *> value may appear" -> OK. The SOURCE leg is the accepted entry
      *> DL; each Procedure Division leg is a sending use (only the RWCS
      *> changes the content).
      *> DERIVED: INITIATE sets LINE-COUNTER to zero
      *> (§1985:XIII.3.5.6 GR4 -> OK): INIT=0000. GENERATE DL is absolute
      *> LINE 5 with no NEXT GROUP (Table 3: rules 3a, 4a, 6d). 0 < 5, so
      *> the current page (§1985:XIII.3.10.8 GR3a -> OK); presented on
      *> line 5 (§1985:XIII.3.10.8 GR4a -> OK); the final setting is that
      *> line (§1985:XIII.3.10.8 GR6d -> OK), so LINE-COUNTER = 5:
      *>   MOVE LINE-COUNTER TO W           -> MOVE=0005
      *>   IF LINE-COUNTER = 5              -> IF=TRUE
      *>   COMPUTE W = LINE-COUNTER * 3 + 1 -> COMPUTE=0016
      *>   ADD LINE-COUNTER 10 GIVING W     -> ADD=0015
      *>   PERFORM P-COUNT LINE-COUNTER TIMES -> TIMES=0005
      *>   WS-ENT (LINE-COUNTER) subscript  -> SUBSCRIPT=ABC
      *> A compiler that refuses one of these contexts, or holds a value
      *> other than the RWCS's, fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2804.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  W      PIC 9(4) VALUE 0.
       01  WS-CNT PIC 9(4) VALUE 0.
       01  WS-TBL.
           02  WS-ENT PIC X(3) OCCURS 9 TIMES.
       01  W-E PIC ZZZ9.
       01  WS-CNT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT1
           PAGE LIMIT IS 60 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS 5.
           02  COLUMN NUMBER IS 1 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT1.
           MOVE LINE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "INIT=" W-E.
           GENERATE DL.
           MOVE LINE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "MOVE=" W-E.
           IF LINE-COUNTER = 5
               DISPLAY "IF=TRUE"
           ELSE
               DISPLAY "IF=FALSE".
           COMPUTE W = LINE-COUNTER * 3 + 1.
           MOVE W TO W-E
           DISPLAY "COMPUTE=" W-E.
           ADD LINE-COUNTER 10 GIVING W.
           MOVE W TO W-E
           DISPLAY "ADD=" W-E.
           PERFORM P-COUNT LINE-COUNTER TIMES.
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "TIMES=" WS-CNT-E.
           MOVE "ABC" TO WS-ENT (LINE-COUNTER).
           DISPLAY "SUBSCRIPT=" WS-ENT (5).
           TERMINATE RPT1.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       P-COUNT.
           ADD 1 TO WS-CNT.
       END PROGRAM G85F2804.
