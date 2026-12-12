      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf36_05
      *> rules: [1985-FMT-XIII.4.4.2]
      *> accept: [85]
      *>---
      *  §1985:XIII.4.4.2 - the general format "INITIATE {report-name-1}
      *    ..." (rendered page 647): one INITIATE names several reports.
      *    (cite.py cannot check a quotation of this format: the whole
      *    format is three words, below its four-word floor.)
      *  §1985:XIII.4.4.4 GR4 - several names act "the same as if a
      *    separate INITIATE statement had been written for each
      *    report-name"; GR1 b and c - "LINE-COUNTER is set to zero" and
      *    PAGE-COUNTER to one, for each named report.
      *  R-X and R-Y are unpaged: DE-X LINE PLUS 2 -> 0 + 2 = 2, DE-Y
      *  LINE PLUS 3 -> 0 + 3 = 3 (§1985:XIII.3.10.8 GR4d.
      *  FAILS IF the second name is refused, or not initiated (its
      *  counters or its GENERATE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3605.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PX ASSIGN TO "g85bf3605x.txt".
           SELECT PY ASSIGN TO "g85bf3605y.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PX REPORT IS R-X.
       FD  PY REPORT IS R-Y.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99    VALUE 99.
       01  WS-PC   PIC 99    VALUE 99.
       01  WS-LC-E PIC Z9.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  R-X.
       01  DE-X TYPE DE LINE PLUS 2.
           02  COLUMN 1 PIC XX VALUE "DX".
       RD  R-Y.
       01  DE-Y TYPE DE LINE PLUS 3.
           02  COLUMN 1 PIC XX VALUE "DY".
       PROCEDURE DIVISION.
       MAIN-1.
           OPEN OUTPUT PX PY.
           INITIATE R-X R-Y.
           MOVE LINE-COUNTER OF R-X TO WS-LC.
           MOVE PAGE-COUNTER OF R-X TO WS-PC.
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "R-X LINE-COUNTER " WS-LC-E " PAGE-COUNTER " WS-PC-E.
           MOVE LINE-COUNTER OF R-Y TO WS-LC.
           MOVE PAGE-COUNTER OF R-Y TO WS-PC.
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "R-Y LINE-COUNTER " WS-LC-E " PAGE-COUNTER " WS-PC-E.
           GENERATE DE-X.
           GENERATE DE-Y.
           MOVE LINE-COUNTER OF R-X TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R-X AFTER GENERATE " WS-LC-E.
           MOVE LINE-COUNTER OF R-Y TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R-Y AFTER GENERATE " WS-LC-E.
           TERMINATE R-X R-Y.
           CLOSE PX PY.
           EXIT PROGRAM.
       END PROGRAM G85BF3605.
      *>--- test
      *> id: g85_f29_08
      *> rules: [1985-GR-XIII.4.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.4.4 GR1 - INITIATE performs, for each named
      *> report: "a. All sum counters are set to zero. b. LINE-COUNTER
      *> is set to zero. c. PAGE-COUNTER is set to one."
      *> Each counter is first given a value other than the one
      *> INITIATE must set, then the report is initiated again (after
      *> an intervening TERMINATE, §1985:XIII.4.4.4 GR3). The sum
      *> counter and PAGE-COUNTER are set by MOVE, which the standard
      *> allows (§1985:XIII.3.19.4 GR6, §1985:XIII.3.5.5 SR6);
      *> LINE-COUNTER is moved by presenting lines.
      *> DERIVATION (unpaged report, §1985:XIII.3.8.4 GR3):
      *>   INITIATE: LC 00 PC 01 SC 00.
      *>   GENERATE DE-G (V 5): line 1 (§1985:XIII.3.10.8 GR4d),
      *>     subtotalling SC 5. MOVE 7 TO PAGE-COUNTER.
      *>   TERMINATE: CF FINAL on line 2 (GR4d), LC 2; SC is reset
      *>     after the footing (§1985:XIII.3.20.4 GR10f).
      *>   MOVE 42 TO the sum counter, MOVE 9 TO PAGE-COUNTER:
      *>     LC 02 PC 09 SC 42.
      *>   INITIATE again: LC 00 PC 01 SC 00.
      *> Fails if any of the three is left at its earlier value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2908.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85f2908.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-V            PIC 9     VALUE 0.
       01  WS-LC           PIC 99    VALUE 0.
       01  WS-PC           PIC 99    VALUE 0.
       01  WS-SC           PIC 99    VALUE 0.
       01  WS-LC-E PIC Z9.
       01  WS-PC-E PIC Z9.
       01  WS-SC-E PIC Z9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DE-G TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE WS-V.
       01  CF-G TYPE CF FINAL LINE PLUS 1.
           02  TOT COLUMN 1 PIC 99 SUM WS-V.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           PERFORM SHOW-COUNTERS.
           MOVE 5 TO WS-V.
           GENERATE DE-G.
           PERFORM SHOW-COUNTERS.
           MOVE 7 TO PAGE-COUNTER.
           TERMINATE RPT.
           MOVE 42 TO TOT.
           MOVE 9 TO PAGE-COUNTER.
           PERFORM SHOW-COUNTERS.
           INITIATE RPT.
           PERFORM SHOW-COUNTERS.
           TERMINATE RPT.
           CLOSE PRT.
           EXIT PROGRAM.
       SHOW-COUNTERS.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE TOT TO WS-SC.
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           MOVE WS-SC TO WS-SC-E
           DISPLAY "LC " WS-LC-E " PC " WS-PC-E " SC " WS-SC-E.
       END PROGRAM G85F2908.
      *>--- test
      *> id: 1985-GR-XIII_4_4_4-2
      *> rules: [1985-GR-XIII.4.4.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.4.4 GR2 (THE INITIATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO PRTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 3.
       01  TYPE IS REPORT HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "TITLE".
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           INITIATE RPT.
           GENERATE DET-LINE.
           TERMINATE RPT.
           CLOSE RFILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM INITRW.
      *>--- test
      *> id: 1985-GR-XIII_4_4_4-3
      *> rules: [1985-GR-XIII.4.4.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.4.4 GR3 (THE INITIATE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           TERMINATE RPT.
           INITIATE RPT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "REINITIATED".
           EXIT PROGRAM.
       END PROGRAM INIT2.
      *>--- test
      *> id: g85_bf37_03
      *> rules: [1985-GR-XIII.4.4.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.4.4 GR4 - one INITIATE naming three reports acts
      * as three INITIATEs, so GR1 b and c apply to EACH report: every
      * LINE-COUNTER becomes zero and every PAGE-COUNTER one.
      * Before the multi-report INITIATE each report has presented a
      * line (LINE-COUNTER 1, no PAGE clause, §1985:XIII.3.10.8 rule
      * 4d) and its PAGE-COUNTER was set by MOVE to 5, 7 and 9
      * (§1985:XIII.3.5.5 SR6), so each counter must change:
      *   BEFORE A=1/5 B=1/7 C=1/9
      *   AFTER  A=0/1 B=0/1 C=0/1   (INITIATE R-C R-A R-B)
      *   GEN    A=1 B=1 C=1         each report runs again
      * A report the INITIATE skipped (only the first or the last
      * name honoured) keeps its 1/n pair and fails the AFTER line.
      * Derivation: §1985:XIII.4.4.4 GR1b and GR1c, §1985:XIII.3.10.8
      * GR4d and GR6d. The ORDER of the three implied INITIATEs has
      * no observable effect a conforming program can see, so only
      * the per-report outcome is pinned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3703.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "G85BF37A.RPT".
           SELECT RPTB ASSIGN TO "G85BF37B.RPT".
           SELECT RPTC ASSIGN TO "G85BF37C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTA
           REPORT IS R-A.
       FD  RPTB
           REPORT IS R-B.
       FD  RPTC
           REPORT IS R-C.
       WORKING-STORAGE SECTION.
       01  WS-LA PIC 9.
       01  WS-LB PIC 9.
       01  WS-LC PIC 9.
       01  WS-PA PIC 9.
       01  WS-PB PIC 9.
       01  WS-PC PIC 9.
       01  WS-LA-E PIC X.
       01  WS-PA-E PIC X.
       01  WS-LB-E PIC X.
       01  WS-PB-E PIC X.
       01  WS-LC-E PIC X.
       01  WS-PC-E PIC X.
       REPORT SECTION.
       RD  R-A.
       01  DA TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC XX VALUE "DA".
       RD  R-B.
       01  DB TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC XX VALUE "DB".
       RD  R-C.
       01  DC TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC XX VALUE "DC".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPTA RPTB RPTC.
           INITIATE R-A.
           INITIATE R-B.
           INITIATE R-C.
           GENERATE DA.
           GENERATE DB.
           GENERATE DC.
           MOVE 5 TO PAGE-COUNTER OF R-A.
           MOVE 7 TO PAGE-COUNTER OF R-B.
           MOVE 9 TO PAGE-COUNTER OF R-C.
           PERFORM TAKE-COUNTERS.
           MOVE WS-LA TO WS-LA-E
           MOVE WS-PA TO WS-PA-E
           MOVE WS-LB TO WS-LB-E
           MOVE WS-PB TO WS-PB-E
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "BEFORE A=" WS-LA-E "/" WS-PA-E " B=" WS-LB-E "/"
               WS-PB-E
               " C=" WS-LC-E "/" WS-PC-E.
           TERMINATE R-A.
           TERMINATE R-B.
           TERMINATE R-C.
           INITIATE R-C R-A R-B.
           PERFORM TAKE-COUNTERS.
           MOVE WS-LA TO WS-LA-E
           MOVE WS-PA TO WS-PA-E
           MOVE WS-LB TO WS-LB-E
           MOVE WS-PB TO WS-PB-E
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "AFTER  A=" WS-LA-E "/" WS-PA-E " B=" WS-LB-E "/"
               WS-PB-E
               " C=" WS-LC-E "/" WS-PC-E.
           GENERATE DA.
           GENERATE DB.
           GENERATE DC.
           PERFORM TAKE-COUNTERS.
           MOVE WS-LA TO WS-LA-E
           MOVE WS-LB TO WS-LB-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "GEN    A=" WS-LA-E " B=" WS-LB-E " C=" WS-LC-E.
           TERMINATE R-A.
           TERMINATE R-B.
           TERMINATE R-C.
           CLOSE RPTA RPTB RPTC.
           EXIT PROGRAM.
       TAKE-COUNTERS.
           MOVE LINE-COUNTER OF R-A TO WS-LA.
           MOVE LINE-COUNTER OF R-B TO WS-LB.
           MOVE LINE-COUNTER OF R-C TO WS-LC.
           MOVE PAGE-COUNTER OF R-A TO WS-PA.
           MOVE PAGE-COUNTER OF R-B TO WS-PB.
           MOVE PAGE-COUNTER OF R-C TO WS-PC.
       END PROGRAM G85BF3703.
      *>--- test
      *> id: g85_f31_02
      *> rules: [1985-SR-XIII.4.4.3-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.4.3 SR1 - INITIATE names report-names each defined by a
      *> report description entry (RD) in the Report Section; two in one
      *> statement. cite.py --check: OK §1985:XIII.4.4.3 SR1 "Report-name-1 must
      *> be defined by a report description entry in the Report Section of the
      *> Data Division."
      *> §1985:XIII.4.4.4 GR1 (cite.py: OK): "LINE-COUNTER is set to zero." and
      *> PAGE-COUNTER is set to one; GR4 (cite.py: OK): the result is the same
      *> as if a separate INITIATE statement had been written for each
      *> report-name.
      *> DERIVATION. Both counters are moved to PIC 9 items (their own size is
      *> the implementor's) after the one INITIATE R-A R-B: "R-A 0 1" and
      *> "R-B 0 1". Then GENERATE R-A's and R-B's details and read the file
      *> back: [A] [B]. Each leg can fail: a refusal of INITIATE R-A R-B, a
      *> report the statement did not initiate (its counters or its GENERATE
      *> fail), or a wrong report bound to a name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3102.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F3102.TXT".
           SELECT CHK ASSIGN TO "G85F3102.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R-A R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 9.
       01  WS-PC   PIC 9.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-LC-E PIC X.
       01  WS-PC-E PIC X.
       REPORT SECTION.
       RD  R-A.
       01  DTL-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X VALUE "A".
       RD  R-B.
       01  DTL-B TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R-A R-B.
           MOVE LINE-COUNTER OF R-A TO WS-LC.
           MOVE PAGE-COUNTER OF R-A TO WS-PC.
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "R-A " WS-LC-E " " WS-PC-E.
           MOVE LINE-COUNTER OF R-B TO WS-LC.
           MOVE PAGE-COUNTER OF R-B TO WS-PC.
           MOVE WS-LC TO WS-LC-E
           MOVE WS-PC TO WS-PC-E
           DISPLAY "R-B " WS-LC-E " " WS-PC-E.
           GENERATE DTL-A.
           GENERATE DTL-B.
           TERMINATE R-A.
           TERMINATE R-B.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           MOVE "N" TO WS-EOF.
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
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G85F3102.
