      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_3_10_6-2
      *> rules: [1985-GR-XIII.3.10.6-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.10.6 GR2 (PRESENTATION RULES TABLES). A refusal:
      *> the rule forbids line 21 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL2199 there; a compiler that accepts
      *> it fails. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RHLIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
           SELECT CVR-FILE ASSIGN TO CVROUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  CVR-FILE
           REPORT IS CVR.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 5
           LAST DETAIL 18.
       01  TYPE IS REPORT HEADING.
           05  LINE NUMBER IS 5.
               10  COLUMN 1 PIC X(5) VALUE "TITLE".
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "ITEM".
       RD  CVR
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 5
           LAST DETAIL 18.
       01  TYPE IS REPORT HEADING NEXT GROUP NEXT PAGE.
           05  LINE NUMBER IS 20.
               10  COLUMN 1 PIC X(5) VALUE "COVER".
       01  CL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "ITEM".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE CVR-FILE.
           INITIATE RPT CVR.
           GENERATE DL.
           GENERATE CL.
           TERMINATE RPT CVR.
           CLOSE RPT-FILE CVR-FILE.
           DISPLAY "REPORT DONE".
           STOP RUN.
      *>--- test
      *> id: pb1003-report-heading-next-page-past-page-limit-85
      *> rules: [1985-GR-XIII.3.10.6-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1003 (review R1-1). The report heading has NEXT GROUP
      *>   NEXT PAGE, so it is alone on the first page and its lower
      *>   limit is the page limit: §1985:XIII.3.10.6 GR2b (cite.py: OK):
      *>   "The last line number on which the report heading report group
      *>   can be presented is the line number specified by integer-1 of
      *>   the PAGE clause", 20. Its relative lines are placed from
      *>   HEADING 1 (GR3b): 1 + 1 - 1 = 1, then 11, then 21, past 20, so
      *>   §1985:XIII.3.15.3 SR1 refuses it (COBOL2199). The refusal
      *>   names the page limit and GR2b, never FIRST DETAIL and
      *>   §1985:XIII.3.8.4 GR1c, whose words exclude a report heading
      *>   with NEXT GROUP NEXT PAGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1003RN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO P1003RN.
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 15 FOOTING 16.
       01 RHG TYPE RH NEXT GROUP NEXT PAGE.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(3) VALUE "RHA".
          02 LINE PLUS 10.
             03 COLUMN 1 PIC X(3) VALUE "RHB".
          02 LINE PLUS 10.
             03 COLUMN 1 PIC X(3) VALUE "RHC".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 9 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb5853_unpaged_report_heading_line_zero_85
      *> rules: [1985-GR-XIII.3.10.6-3]
      *> accept: [85]
      *> output-file: {name: pb5853b.txt, expected: pb5853_unpaged_report_heading_line_zero_85.exp}
      *>---
      *> A report heading LINE PLUS 0 in a report with no PAGE clause
      *> is presented on line 0 (kb/Work PB5853). The rules, each
      *> cite.py --check OK: §1985:XIII.3.5.6 GR4 - INITIATE sets
      *> LINE-COUNTER to zero. §1985:XIII.3.10.6 GR3d - the first
      *> line is presented on the line obtained by "adding the
      *> content of its LINE-COUNTER (in this case, zero) to the
      *> integer of the first LINE NUMBER clause".
      *> §1985:XIII.3.10.8 GR4d - the detail's first line is
      *> LINE-COUNTER + 1.
      *> Derivation: the first GENERATE presents RH1, R on 0 + 0 = 0,
      *> then D1, A on 0 + 1 = 1: LINE-COUNTER 1. Why it can fail: an
      *> engine that moves line 0 to line 1 prints 002.
      *> The file: R on the device's first line, A on the next.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5853B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb5853b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-LC PIC 9(3).
       01  W-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1.
       01  RH1 TYPE REPORT HEADING.
           05  LINE PLUS 0.
               10  COLUMN 1 PIC X VALUE "R".
       01  D1 TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO W-LC.
           MOVE W-LC TO W-LC-E
           DISPLAY "LC1 " W-LC-E.
           TERMINATE R1.
           CLOSE PRTF.
           EXIT PROGRAM.
       END PROGRAM PB5853B.
      *>--- test
      *> id: g85_bf36_01
      *> rules: [1985-GR-XIII.3.10.6-3, 1985-GR-XIII.3.10.6-5, 1985-GR-XIII.3.10.7-3, 1985-GR-XIII.3.10.6-p1, 1985-GR-XIII.3.10.7-p1]
      *> accept: [85]
      *>---
      *  §1985:XIII.3.10.6 GR3 - report heading first print line: a.
      *    absolute "on the line number specified by the integer of its
      *    LINE NUMBER clause"; b. relative, paged: "adding the integer
      *    of the first LINE NUMBER clause and the value obtained by
      *    subtracting 1 from the value of integer-2 of the HEADING
      *    phrase"; c. no LINE NUMBER clause: "The report heading report
      *    group is not presented"; d. unpaged: "adding the content of
      *    its LINE-COUNTER (in this case, zero) to the integer of the
      *    first LINE NUMBER clause".
      *  §1985:XIII.3.10.6 GR5 - its final LINE-COUNTER: a. absolute
      *    NEXT GROUP: "places the NEXT GROUP integer into
      *    LINE-COUNTER"; b. relative: the sum of the NEXT GROUP integer
      *    and the final print line; c. NEXT GROUP NEXT PAGE: "places
      *    zero into LINE-COUNTER"; d. none: the final print line; e.
      *    "LINE-COUNTER is unaffected by the processing of a
      *    nonprintable report group". §1985:XIII.3.10.6 GR4 c: with
      *    NEXT GROUP NEXT PAGE the report heading is "presented
      *    entirely by itself on the first page".
      *  §1985:XIII.3.10.7 GR3 - page heading first print line: a.
      *    absolute integer; b. relative: after a report heading on the
      *    same page "the sum of the final LINE-COUNTER setting
      *    established by the report heading report group and the
      *    integer of the first LINE NUMBER clause of the page heading
      *    report group", "Otherwise" integer + HEADING - 1. (Folio
      *    XIII-31 is transcribed from the GovInfo scan, kb/Work
      *    PB5789. Its b. is also what §1985:XIII.3.16.4 GR4 and
      *    §1985:XIII.3.10.6 GR5 require: "The NEXT GROUP clause of a
      *    report heading report group can affect the location at
      *    which the page heading report group is presented".)
      *    §1985:XIII.3.10.7 GR4 a:
      *    the page heading's final LINE-COUNTER is its final print
      *    line.
      *  Body groups: §1985:XIII.3.10.8 GR4 b, LINE-COUNTER below FIRST
      *    DETAIL puts the first body group on the FIRST DETAIL line.
      *  §1985:XIII.4.9.4 GR4 - a USE BEFORE REPORTING procedure runs
      *    "just before the named report group is produced", so each
      *    "BEFORE PH" line shows the report heading's final
      *    LINE-COUNTER.
      *  DERIVATION (PAGE LIMIT 20; LINE-COUNTER 0 after INITIATE):
      *   R-A HEADING 2 FD 8: RH LINE 3 NEXT GROUP 5 -> line 3 (3a), LC
      *       5 (5a); PH LINE PLUS 1 -> 5 + 1 = 6; DE -> FD 8.
      *   R-B HEADING 2 FD 8: RH LINE PLUS 2, LINE PLUS 1, NEXT GROUP
      *       PLUS 1 -> 2 + (2 - 1) = 3 (3b) and 4; LC 4 + 1 = 5 (5b);
      *       PH LINE 6 (PH 3a); DE -> 8.
      *   R-C HEADING 2 FD 6: RH LINE 2 NEXT GROUP NEXT PAGE -> page 1
      *       line 2 alone; LC 0 (5c); page 2: PH LINE PLUS 2, no report
      *       heading on this page -> 2 + (2 - 1) = 3; DE -> FD 6.
      *   R-D HEADING 2 FD 8: RH LINE 2, LINE PLUS 1 -> 2, 3; LC 3 (5d);
      *       PH LINE PLUS 2 -> 3 + 2 = 5; DE -> 8.
      *   R-G HEADING 3 FD 8: RH with no LINE (nonprintable, 3c) - not
      *       presented, LC stays 0 (5e); PH LINE PLUS 1 -> 1 + (3 - 1)
      *       = 3 (the "Otherwise" arm); DE -> 8.
      *   R-E unpaged: RH LINE PLUS 2 NEXT GROUP PLUS 3 -> 0 + 2 = 2
      *       (3d), LC 2 + 3 = 5 (5b); DE LINE PLUS 1 -> 6, LC 6.
      *   R-F unpaged: RH LINE PLUS 1, LINE PLUS 1 -> 1, 2 (3d), LC 2
      *       (5d); DE LINE PLUS 2 -> 4, LC 4.
      *  FAILS IF the heading formula, a NEXT GROUP arm or the
      *  "presented on this page" test is wrong: each moves a line or a
      *  counter.
      *  The read-back numbers each physical line (a form feed starts a
      *  new page) and shows only non-blank lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3601.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf3601.txt".
           SELECT CHK ASSIGN TO "g85bf3601.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R-A R-B R-C R-D R-G R-E R-F.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-LC-E PIC Z9.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-A PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 8
                LAST DETAIL 15 FOOTING 17.
       01  RH-A TYPE RH LINE 3 NEXT GROUP 5.
           02  COLUMN 1 PIC X(4) VALUE "RHA".
       01  PH-A TYPE PH LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "PHA".
       01  DE-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "DEA".
       RD  R-B PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 8
                LAST DETAIL 15 FOOTING 17.
       01  RH-B TYPE RH NEXT GROUP PLUS 1.
           02  LINE PLUS 2.
               03  COLUMN 1 PIC X(4) VALUE "RHB1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "RHB2".
       01  PH-B TYPE PH LINE 6.
           02  COLUMN 1 PIC X(4) VALUE "PHB".
       01  DE-B TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "DEB".
       RD  R-C PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 6
                LAST DETAIL 15 FOOTING 17.
       01  RH-C TYPE RH LINE 2 NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC X(4) VALUE "RHC".
       01  PH-C TYPE PH LINE PLUS 2.
           02  COLUMN 1 PIC X(4) VALUE "PHC".
       01  DE-C TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "DEC".
       RD  R-D PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 8
                LAST DETAIL 15 FOOTING 17.
       01  RH-D TYPE RH.
           02  LINE 2.
               03  COLUMN 1 PIC X(4) VALUE "RHD1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "RHD2".
       01  PH-D TYPE PH LINE PLUS 2.
           02  COLUMN 1 PIC X(4) VALUE "PHD".
       01  DE-D TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "DED".
       RD  R-G PAGE LIMIT 20 LINES HEADING 3 FIRST DETAIL 8
                LAST DETAIL 15 FOOTING 17.
       01  RH-G TYPE RH.
           02  RH-G-N PIC 9 SOURCE WS-PG.
       01  PH-G TYPE PH LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "PHG".
       01  DE-G TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "DEG".
       RD  R-E.
       01  RH-E TYPE RH LINE PLUS 2 NEXT GROUP PLUS 3.
           02  COLUMN 1 PIC X(4) VALUE "RHE".
       01  DE-E TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "DEE".
       RD  R-F.
       01  RH-F TYPE RH.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "RHF1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "RHF2".
       01  DE-F TYPE DE LINE PLUS 2.
           02  COLUMN 1 PIC X(4) VALUE "DEF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DA SECTION.
           USE BEFORE REPORTING PH-A.
       DA-1.
           MOVE LINE-COUNTER OF R-A TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH-A LINE-COUNTER " WS-LC-E.
       DB SECTION.
           USE BEFORE REPORTING PH-B.
       DB-1.
           MOVE LINE-COUNTER OF R-B TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH-B LINE-COUNTER " WS-LC-E.
       DC SECTION.
           USE BEFORE REPORTING PH-C.
       DC-1.
           MOVE LINE-COUNTER OF R-C TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH-C LINE-COUNTER " WS-LC-E.
       DD SECTION.
           USE BEFORE REPORTING PH-D.
       DD-1.
           MOVE LINE-COUNTER OF R-D TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH-D LINE-COUNTER " WS-LC-E.
       DG SECTION.
           USE BEFORE REPORTING PH-G.
       DG-1.
           MOVE LINE-COUNTER OF R-G TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH-G LINE-COUNTER " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           DISPLAY "==== R-A".
           OPEN OUTPUT PRT.
           INITIATE R-A.
           GENERATE DE-A.
           TERMINATE R-A.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-B".
           OPEN OUTPUT PRT.
           INITIATE R-B.
           GENERATE DE-B.
           TERMINATE R-B.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-C".
           OPEN OUTPUT PRT.
           INITIATE R-C.
           GENERATE DE-C.
           TERMINATE R-C.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-D".
           OPEN OUTPUT PRT.
           INITIATE R-D.
           GENERATE DE-D.
           TERMINATE R-D.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-G".
           OPEN OUTPUT PRT.
           INITIATE R-G.
           GENERATE DE-G.
           TERMINATE R-G.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-E".
           OPEN OUTPUT PRT.
           INITIATE R-E.
           GENERATE DE-E.
           MOVE LINE-COUNTER OF R-E TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER DE-E LINE-COUNTER " WS-LC-E.
           TERMINATE R-E.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-F".
           OPEN OUTPUT PRT.
           INITIATE R-F.
           GENERATE DE-F.
           MOVE LINE-COUNTER OF R-F TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER DE-F LINE-COUNTER " WS-LC-E.
           TERMINATE R-F.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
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
       END PROGRAM G85BF3601.
      *>--- test
      *> id: 1985-GR-XIII_3_10_6-4
      *> rules: [1985-GR-XIII.3.10.6-4]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.10.6 GR4 (PRESENTATION RULES TABLES). A refusal:
      *> the rule forbids line 19 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL2284 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNG.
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
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 10
           LAST DETAIL 50.
       01  TYPE IS REPORT HEADING
           LINE NUMBER IS 2
           NEXT GROUP IS 12.
           05  COLUMN 1 PIC X(5) VALUE "TITLE".
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "LINE1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_f01_04
      *> rules: [1985-GR-XIII.3.10.6-4, 1985-GR-XIII.3.10.8-5, 1985-GR-XIII.3.10.9-4]
      *> accept: [85]
      *>---
      *> Next group rules of the presentation rules tables, each in a
      *> form the rule permits, and the LINE-COUNTER it leaves.
      *> Every report: PAGE 20, HEADING 1, FIRST DETAIL 5, LAST DETAIL 9,
      *> FOOTING 10. A USE BEFORE REPORTING procedure runs just before
      *> its group is produced (§1985:XIII.4.9.4 GR4) and shows the
      *> report's PAGE-COUNTER and LINE-COUNTER.
      *> §1985:XIII.3.10.6 GR4 a - RA's report heading LINE 1 NEXT GROUP
      *> 3 (3 > 1, 3 < FIRST DETAIL 5): LINE-COUNTER 3 (rule 5a), so the
      *> PLUS 1 page heading starts on line 4. GR4 b - RB's NEXT GROUP
      *> PLUS 2 (2 + 1 < 5): LINE-COUNTER 3 (rule 5b). GR4 c - RC's NEXT
      *> GROUP NEXT PAGE: the heading is alone on page 1; the page heading
      *> and the detail come on page 2, and no page footing on page 1.
      *> §1985:XIII.3.10.8 GR5 - RA's details carry absolute NEXT GROUP
      *> at both bounds: DE-A 10 (= FOOTING) and DE-B 5 (= FIRST DETAIL).
      *> §1985:XIII.3.10.9 GR4 a - RA's page footing LINE 11 NEXT GROUP 13
      *> (13 > 11, 13 <= 20): LINE-COUNTER 13, report footing PLUS 2 on
      *> 15. GR4 b - RB's NEXT GROUP PLUS 2 (2 + 11 <= 20): the same 13.
      *> A compiler that refuses a legal next group or sets another
      *> LINE-COUNTER fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0104.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "G85F0104A.TXT".
           SELECT FB ASSIGN TO "G85F0104B.TXT".
           SELECT FC ASSIGN TO "G85F0104C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           REPORT IS RA.
       FD  FB
           REPORT IS RB.
       FD  FC
           REPORT IS RC.
       WORKING-STORAGE SECTION.
       01  WS-LC                   PIC 99.
       01  WS-PC                   PIC 9.
       01  WS-PC-E PIC X.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RA
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 5
           LAST DETAIL 9
           FOOTING 10.
       01  RHA TYPE IS REPORT HEADING
           LINE NUMBER IS 1
           NEXT GROUP IS 3.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RH".
       01  PHA TYPE IS PAGE HEADING
           LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PH".
       01  DEA TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS 10.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DE-A".
       01  DEB TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS 5.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DE-B".
       01  PFA TYPE IS PAGE FOOTING
           LINE NUMBER IS 11
           NEXT GROUP IS 13.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PF".
       01  RFA TYPE IS REPORT FOOTING
           LINE NUMBER IS PLUS 2.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RF".
       RD  RB
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 5
           LAST DETAIL 9
           FOOTING 10.
       01  RHB TYPE IS REPORT HEADING
           LINE NUMBER IS 1
           NEXT GROUP IS PLUS 2.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RH".
       01  PHB TYPE IS PAGE HEADING
           LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PH".
       01  DEC TYPE IS DETAIL
           LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "DE".
       01  PFB TYPE IS PAGE FOOTING
           LINE NUMBER IS 11
           NEXT GROUP IS PLUS 2.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PF".
       01  RFB TYPE IS REPORT FOOTING
           LINE NUMBER IS PLUS 2.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RF".
       RD  RC
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 5
           LAST DETAIL 9
           FOOTING 10.
       01  RHC TYPE IS REPORT HEADING
           LINE NUMBER IS 1
           NEXT GROUP IS NEXT PAGE.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RH".
       01  PHC TYPE IS PAGE HEADING
           LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PH".
       01  DED TYPE IS DETAIL
           LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "DE".
       01  PFC TYPE IS PAGE FOOTING
           LINE NUMBER IS 11.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RHA SECTION.
           USE BEFORE REPORTING RHA.
       U-RHA-P.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RA RH   PG " WS-PC-E " LC " WS-LC-E.
       U-PHA SECTION.
           USE BEFORE REPORTING PHA.
       U-PHA-P.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RA PH   PG " WS-PC-E " LC " WS-LC-E.
       U-DEA SECTION.
           USE BEFORE REPORTING DEA.
       U-DEA-P.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RA DE-A PG " WS-PC-E " LC " WS-LC-E.
       U-DEB SECTION.
           USE BEFORE REPORTING DEB.
       U-DEB-P.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RA DE-B PG " WS-PC-E " LC " WS-LC-E.
       U-PFA SECTION.
           USE BEFORE REPORTING PFA.
       U-PFA-P.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RA PF   PG " WS-PC-E " LC " WS-LC-E.
       U-RFA SECTION.
           USE BEFORE REPORTING RFA.
       U-RFA-P.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RA RF   PG " WS-PC-E " LC " WS-LC-E.
       U-RHB SECTION.
           USE BEFORE REPORTING RHB.
       U-RHB-P.
           MOVE PAGE-COUNTER OF RB TO WS-PC.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RB RH   PG " WS-PC-E " LC " WS-LC-E.
       U-PHB SECTION.
           USE BEFORE REPORTING PHB.
       U-PHB-P.
           MOVE PAGE-COUNTER OF RB TO WS-PC.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RB PH   PG " WS-PC-E " LC " WS-LC-E.
       U-DEC SECTION.
           USE BEFORE REPORTING DEC.
       U-DEC-P.
           MOVE PAGE-COUNTER OF RB TO WS-PC.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RB DE   PG " WS-PC-E " LC " WS-LC-E.
       U-PFB SECTION.
           USE BEFORE REPORTING PFB.
       U-PFB-P.
           MOVE PAGE-COUNTER OF RB TO WS-PC.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RB PF   PG " WS-PC-E " LC " WS-LC-E.
       U-RFB SECTION.
           USE BEFORE REPORTING RFB.
       U-RFB-P.
           MOVE PAGE-COUNTER OF RB TO WS-PC.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RB RF   PG " WS-PC-E " LC " WS-LC-E.
       U-RHC SECTION.
           USE BEFORE REPORTING RHC.
       U-RHC-P.
           MOVE PAGE-COUNTER OF RC TO WS-PC.
           MOVE LINE-COUNTER OF RC TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RC RH   PG " WS-PC-E " LC " WS-LC-E.
       U-PHC SECTION.
           USE BEFORE REPORTING PHC.
       U-PHC-P.
           MOVE PAGE-COUNTER OF RC TO WS-PC.
           MOVE LINE-COUNTER OF RC TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RC PH   PG " WS-PC-E " LC " WS-LC-E.
       U-DED SECTION.
           USE BEFORE REPORTING DED.
       U-DED-P.
           MOVE PAGE-COUNTER OF RC TO WS-PC.
           MOVE LINE-COUNTER OF RC TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RC DE   PG " WS-PC-E " LC " WS-LC-E.
       U-PFC SECTION.
           USE BEFORE REPORTING PFC.
       U-PFC-P.
           MOVE PAGE-COUNTER OF RC TO WS-PC.
           MOVE LINE-COUNTER OF RC TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RC PF   PG " WS-PC-E " LC " WS-LC-E.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT FA FB FC.
           INITIATE RA.
           GENERATE DEA.
           GENERATE DEA.
           GENERATE DEB.
           TERMINATE RA.
           MOVE PAGE-COUNTER OF RA TO WS-PC.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RA END  PG " WS-PC-E " LC " WS-LC-E.
           INITIATE RB.
           GENERATE DEC.
           TERMINATE RB.
           MOVE PAGE-COUNTER OF RB TO WS-PC.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RB END  PG " WS-PC-E " LC " WS-LC-E.
           INITIATE RC.
           GENERATE DED.
           TERMINATE RC.
           MOVE PAGE-COUNTER OF RC TO WS-PC.
           MOVE LINE-COUNTER OF RC TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RC END  PG " WS-PC-E " LC " WS-LC-E.
           CLOSE FA FB FC.
           EXIT PROGRAM.
       END PROGRAM G85F0104.
      *>--- test
      *> id: pb7008_page_heading_after_report_heading_85
      *> rules: [1985-GR-XIII.3.10.7-1]
      *> accept: [85]
      *>---
      *> kb/Work PB7008. The boundary the refused twin
      *>   pb7008_page_heading_below_report_heading_85 leaves legal.
      *>   The report heading prints on line 2 and its NEXT GROUP
      *>   PLUS 1 makes its final LINE-COUNTER setting 3
      *>   (§1985:XIII.3.10.6 GR5b). §1985:XIII.3.10.7 GR1 (cite.py
      *>   OK): the page heading's first line is "one greater than
      *>   the final LINE-COUNTER setting established by the report
      *>   heading", 4, and its absolute LINE 4 is that line:
      *>   "BEFORE PH 03", "BEFORE DE 04", "AFTER TERMINATE 05" as
      *>   pb1003_page_heading_after_report_heading_85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7008HP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO P7008HPX.
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 5
           LAST DETAIL 9 FOOTING 9.
       01 RHG TYPE RH LINE 2 NEXT GROUP PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RHA".
       01 PHG TYPE PH LINE 4.
          02 COLUMN 1 PIC X(3) VALUE "PHA".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 9 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH " WS-LC-E.
       DE-USE SECTION.
           USE BEFORE REPORTING D1.
       DE-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE DE " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER TERMINATE " WS-LC-E.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB7008HP.
      *>--- test
      *> id: pb7008_page_heading_below_report_heading_85
      *> rules: [1985-GR-XIII.3.10.7-1]
      *>---
      *> kb/Work PB7008. As pb7008_page_heading_after_report_heading_85
      *>   but the page heading is at LINE 3, the report heading's
      *>   final LINE-COUNTER setting. §1985:XIII.3.10.7 GR1 (cite.py
      *>   OK): its first line is "one greater than the final
      *>   LINE-COUNTER setting established by the report heading",
      *>   4, and §1985:XIII.3.15.3 SR1 forbids a line outside the
      *>   vertical subdivision: refused COBOL2199 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7008HN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO P7008HNX.
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 5
           LAST DETAIL 9 FOOTING 9.
       01 RHG TYPE RH LINE 2 NEXT GROUP PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RHA".
       01 PHG TYPE PH LINE 3.
          02 COLUMN 1 PIC X(3) VALUE "PHA".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 9 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH " WS-LC-E.
       DE-USE SECTION.
           USE BEFORE REPORTING D1.
       DE-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE DE " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER TERMINATE " WS-LC-E.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb5789_page_heading_relative_after_rh_85
      *> rules: [1985-GR-XIII.3.10.7-1, 1985-GR-XIII.3.10.7-3, 1985-GR-XIII.3.10.7-4, 1985-GR-XIII.3.10.7-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5789. A relative page heading after a report heading
      *>   whose NEXT GROUP leaves LINE-COUNTER at 4.
      *> DERIVATION. RH LINE 3 NEXT GROUP 4: the final LINE-COUNTER
      *>   setting is the NEXT GROUP integer, 4 (§1985:XIII.3.10.6
      *>   GR5a): "BEFORE PH 04". §1985:XIII.3.10.7 GR3b: the page
      *>   heading's first line is that setting plus its LINE integer,
      *>   4 + 1 = 5, which is not above the upper limit 4 + 1 = 5
      *>   (GR1: "one greater than the final LINE-COUNTER setting
      *>   established by the report heading"). GR4a: its final
      *>   LINE-COUNTER is its last line, 5: "BEFORE DE 05".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789PR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789PR.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 3 FIRST DETAIL 6
           LAST DETAIL 8 FOOTING 9.
       01 RHG TYPE RH LINE 3 NEXT GROUP 4.
          02 COLUMN 1 PIC X(2) VALUE "RH".
       01 PHG TYPE PH LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "PH".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH " WS-LC-E.
       DE-USE SECTION.
           USE BEFORE REPORTING D1.
       DE-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE DE " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB5789PR.
      *>--- test
      *> id: pb1003-page-heading-on-first-detail-85
      *> rules: [1985-GR-XIII.3.10.7-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1003. The report heading RHG ends on line 3 and has
      *>   no NEXT GROUP clause, so its final LINE-COUNTER setting is 3
      *>   (§1985:XIII.3.10.6 GR5d). §1985:XIII.3.16.4 GR4 (cite.py: OK):
      *>   "The NEXT GROUP clause of a report heading report group can
      *>   affect the location at which the page heading report group is
      *>   presented": the page heading follows the report heading on the
      *>   first page, its relative lines on lines 4 and 5. FIRST DETAIL
      *>   is 5, and §1985:XIII.3.8.4 GR1c (cite.py: OK): "Report heading
      *>   (without NEXT GROUP NEXT PAGE) and page heading report groups
      *>   may not be presented on or beyond the line number specified by
      *>   integer-3": refused (COBOL2199). The legal side, one page
      *>   heading line, is pb1003_page_heading_after_report_heading_85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1003PH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO P1003PH.
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 5
           LAST DETAIL 9 FOOTING 9.
       01 RHG TYPE RH.
          02 LINE 2.
             03 COLUMN 1 PIC X(3) VALUE "RHA".
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(3) VALUE "RHB".
       01 PHG TYPE PH.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(3) VALUE "PHA".
          02 LINE PLUS 1.
             03 COLUMN 5 PIC X(3) VALUE "PHB".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 9 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb1003_page_heading_after_report_heading_85
      *> rules: [1985-GR-XIII.3.10.7-2]
      *> accept: [85]
      *>---
      *> kb/Work PB1003. The legal side of
      *>   pb1003-page-heading-on-first-detail-85: the page heading after
      *>   the report heading ends on the line before FIRST DETAIL.
      *> DERIVATION. The report heading prints on line 2 and its NEXT
      *>   GROUP PLUS 1 makes its final LINE-COUNTER setting 2 + 1 = 3
      *>   (§1985:XIII.3.10.6 GR5b): "BEFORE PH 03". The page heading
      *>   follows it on the first page (§1985:XIII.3.16.4 GR4: "The NEXT
      *>   GROUP clause of a report heading report group can affect the
      *>   location at which the page heading report group is
      *>   presented"), its LINE PLUS 1 on line 4, before FIRST DETAIL 5
      *>   (§1985:XIII.3.8.4 GR1c): "BEFORE DE 04". LINE-COUNTER 4 is less
      *>   than FIRST DETAIL, so the detail is presented "on the line
      *>   specified by the FIRST DETAIL phrase" (§1985:XIII.3.10.8 GR4b),
      *>   5: "AFTER TERMINATE 05".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1003HP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO P1003HP.
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 5
           LAST DETAIL 9 FOOTING 9.
       01 RHG TYPE RH LINE 2 NEXT GROUP PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RHA".
       01 PHG TYPE PH LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "PHA".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 9 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH " WS-LC-E.
       DE-USE SECTION.
           USE BEFORE REPORTING D1.
       DE-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE DE " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER TERMINATE " WS-LC-E.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB1003HP.
      *>--- test
      *> id: pb5789_page_heading_nonprintable_85
      *> rules: [1985-GR-XIII.3.10.7-3, 1985-GR-XIII.3.10.7-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5789. A page heading report group with no LINE
      *>   clause is nonprintable.
      *> DERIVATION. RH LINE 3 NEXT GROUP 4 leaves LINE-COUNTER at 4
      *>   (§1985:XIII.3.10.6 GR5a): "BEFORE PH 04". §1985:XIII.3.10.7
      *>   GR3c: "The page heading report group is not presented";
      *>   GR4b: "LINE-COUNTER is unaffected by the processing of a
      *>   nonprintable report group": "BEFORE DE 04".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789NP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789NP.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 3 FIRST DETAIL 6
           LAST DETAIL 8 FOOTING 9.
       01 RHG TYPE RH LINE 3 NEXT GROUP 4.
          02 COLUMN 1 PIC X(2) VALUE "RH".
       01 PHG TYPE PH.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH " WS-LC-E.
       DE-USE SECTION.
           USE BEFORE REPORTING D1.
       DE-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE DE " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB5789NP.
