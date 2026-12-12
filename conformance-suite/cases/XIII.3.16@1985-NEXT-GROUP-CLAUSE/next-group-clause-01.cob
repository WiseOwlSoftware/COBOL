      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_16_2
      *> rules: [1985-FMT-XIII.3.16.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.16.2 (THE NEXT GROUP CLAUSE). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-A.
       REPORT SECTION.
       RD  RPT-A
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 18
           FOOTING 19.
       01  DET-LINE TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS PAGE.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT-A.
           GENERATE DET-LINE.
           TERMINATE RPT-A.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf36_03
      *> rules: [1985-GR-XIII.3.16.4-1, 1985-GR-XIII.3.16.4-2, 1985-GR-XIII.3.16.4-3, 1985-GR-XIII.3.16.4-4, 1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *>---
      *  §1985:XIII.3.16.4 GR1 - "Any positioning of the page specified
      *    by the NEXT GROUP clause takes place after the presentation
      *    of the report group in which the clause appears": each group
      *    below prints where its own LINE clause puts it.
      *  §1985:XIII.3.16.4 GR2 - the RWCS uses NEXT GROUP with the TYPE
      *    and PAGE clauses and LINE-COUNTER "to determine a new value
      *    for LINE-COUNTER" (the values follow §1985:XIII.3.10.6 GR5,
      *    §1985:XIII.3.10.8 GR6 and §1985:XIII.3.10.9 GR5).
      *  §1985:XIII.3.16.4 GR3 - "The NEXT GROUP clause is ignored by
      *    the report writer control system when it is specified on a
      *    control footing report group that is at a level other than
      *    the highest level at which a control break is detected";
      *    §1985:XIII.3.10.8 GR6 b first paragraph: that footing's final
      *    LINE-COUNTER "is the line number on which the final print
      *    line of the control footing report group was presented".
      *  §1985:XIII.3.16.4 GR4 - a body group's NEXT GROUP moves the
      *    next body group; a report heading's moves the page heading; a
      *    page footing's moves the report footing.
      *  R-3 CONTROLS WS-MAJ WS-MIN, PAGE LIMIT 40 HEADING 1 FD 3 LD 30
      *  FOOTING 35; CF-MIN NEXT GROUP PLUS 3, CF-MAJ NEXT GROUP PLUS 2.
      *  Control footings see the prior control values (§1985:XIII.4.3.4
      *  GR6); TERMINATE acts "as though a control break has been sensed
      *  in the most major control data-name" (§1985:XIII.4.7.4 GR1).
      *   A1: DE line 3, LC 3.
      *   A2: minor break, CF-MIN is the highest level: line 4, LC 4 + 3
      *       = 7 (GR2, GR4: it moves the next body group); DE 8.
      *   B1: major break: CF-MIN line 9, NEXT GROUP ignored, LC 9 (GR3;
      *       "BEFORE CF-MAJ" shows 09, not 12); CF-MAJ line 10, LC 12;
      *       DE 13.
      *   TERMINATE: CF-MIN 14 (LC 14, ignored again), CF-MAJ 15.
      *  R-4 PAGE LIMIT 30 HEADING 1 FD 8 LD 15 FOOTING 20:
      *   RH LINE 2 NEXT GROUP 4 -> line 2, LC 4; PH LINE PLUS 1 -> 4 +
      *   1 = 5; DE -> FD 8; at TERMINATE PF LINE 22 NEXT GROUP 24 ->
      *   line 22, LC 24; RF LINE PLUS 2 -> 24 + 2 = 26
      *   (§1985:XIII.3.10.10 GR3b.
      *  FAILS IF a lower-level footing's NEXT GROUP is honoured, or a
      *  heading's or page footing's NEXT GROUP does not move the group
      *  that follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3603.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf3603.txt".
           SELECT CHK ASSIGN TO "g85bf3603.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R-3 R-4.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-LC   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-MAJ  PIC X     VALUE SPACE.
       01  WS-MIN  PIC 9     VALUE 0.
       01  WS-LC-E PIC Z9.
       01  WS-MIN-E PIC X.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-3 CONTROLS ARE WS-MAJ WS-MIN
                PAGE LIMIT 40 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 30 FOOTING 35.
       01  DE-3 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
           02  COLUMN 2 PIC X SOURCE WS-MAJ.
           02  COLUMN 3 PIC 9 SOURCE WS-MIN.
       01  CF-MIN TYPE CF WS-MIN LINE PLUS 1 NEXT GROUP PLUS 3.
           02  COLUMN 1 PIC XX VALUE "FI".
           02  COLUMN 3 PIC 9 SOURCE WS-MIN.
       01  CF-MAJ TYPE CF WS-MAJ LINE PLUS 1 NEXT GROUP PLUS 2.
           02  COLUMN 1 PIC XX VALUE "FA".
           02  COLUMN 3 PIC X SOURCE WS-MAJ.
       RD  R-4 PAGE LIMIT 30 LINES HEADING 1 FIRST DETAIL 8
                LAST DETAIL 15 FOOTING 20.
       01  RH-4 TYPE RH LINE 2 NEXT GROUP 4.
           02  COLUMN 1 PIC X(3) VALUE "RH4".
       01  PH-4 TYPE PH LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "PH4".
       01  DE-4 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE4".
       01  PF-4 TYPE PF LINE 22 NEXT GROUP 24.
           02  COLUMN 1 PIC X(3) VALUE "PF4".
       01  RF-4 TYPE RF LINE PLUS 2.
           02  COLUMN 1 PIC X(3) VALUE "RF4".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DMI SECTION.
           USE BEFORE REPORTING CF-MIN.
       DMI-1.
           MOVE LINE-COUNTER OF R-3 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE CF-MIN LINE-COUNTER " WS-LC-E.
       DMA SECTION.
           USE BEFORE REPORTING CF-MAJ.
       DMA-1.
           MOVE LINE-COUNTER OF R-3 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE CF-MAJ LINE-COUNTER " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           DISPLAY "==== R-3".
           OPEN OUTPUT PRT.
           INITIATE R-3.
           MOVE "A" TO WS-MAJ.
           MOVE 1 TO WS-MIN.
           GENERATE DE-3.
           PERFORM SHOW-LC.
           MOVE 2 TO WS-MIN.
           GENERATE DE-3.
           PERFORM SHOW-LC.
           MOVE "B" TO WS-MAJ.
           MOVE 1 TO WS-MIN.
           GENERATE DE-3.
           PERFORM SHOW-LC.
           TERMINATE R-3.
           CLOSE PRT.
           PERFORM READ-BACK.
           DISPLAY "==== R-4".
           OPEN OUTPUT PRT.
           INITIATE R-4.
           GENERATE DE-4.
           TERMINATE R-4.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       SHOW-LC.
           MOVE LINE-COUNTER OF R-3 TO WS-LC.
           MOVE WS-MIN TO WS-MIN-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER DE-3 " WS-MAJ WS-MIN-E " LINE-COUNTER "
               WS-LC-E.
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
       END PROGRAM G85BF3603.
      *>--- test
      *> id: pb5824_terminate_break_at_final_85
      *> rules: [1985-GR-XIII.3.16.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5824. §1985:XIII.3.16.4 GR3: NEXT GROUP is ignored on
      *> a control footing "at a level other than the highest level at
      *> which a control break is detected". The determination
      *> D-85-TERMINATE-BREAK (docs/conformance/3/): at TERMINATE the
      *> break is at the highest level of the control hierarchy, FINAL
      *> when FINAL is written ("FINAL, if specified, is the highest
      *> control", §1985:XIII.3.7.4 GR1), otherwise the major control.
      *> RA (CONTROLS ARE FINAL WS-M): DA on line 1, CA on line 2 with
      *> its NEXT GROUP PLUS 3 ignored (CF WS-M is below FINAL), FA on
      *> line 3: LC 03. RB (CONTROLS ARE WS-M): DB 1, CB 2 and its NEXT
      *> GROUP PLUS 3 applies (WS-M is the highest level), so 5, FB on
      *> line 6: LC 06. A compiler that took the level from the major
      *> control data-name in both prints 06 twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5824TF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5824.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RA RB.
       WORKING-STORAGE SECTION.
       01  WS-M    PIC 9 VALUE 1.
       01  WS-LC   PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RA CONTROLS ARE FINAL WS-M.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DA".
       01  CA TYPE CF WS-M LINE PLUS 1 NEXT GROUP PLUS 3.
           02  COLUMN 1 PIC XX VALUE "CA".
       01  FA TYPE RF LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "FA".
           02  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
       RD  RB CONTROLS ARE WS-M.
       01  DB TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DB".
       01  CB TYPE CF WS-M LINE PLUS 1 NEXT GROUP PLUS 3.
           02  COLUMN 1 PIC XX VALUE "CB".
       01  FB TYPE RF LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "FB".
           02  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRT.
           INITIATE RA.
           GENERATE DA. TERMINATE RA.
           MOVE LINE-COUNTER OF RA TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "FINAL-WRITTEN LC " WS-LC-E.
           INITIATE RB.
           GENERATE DB. TERMINATE RB.
           MOVE LINE-COUNTER OF RB TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "NO-FINAL LC " WS-LC-E.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM PB5824TF.
      *>--- test
      *> id: 1985-GR-XIII_3_16_4-4
      *> rules: [1985-GR-XIII.3.16.4-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.16.4 GR4 (THE NEXT GROUP CLAUSE). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       77  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           FIRST DETAIL 5
           LAST DETAIL 18.
       01  D1 TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS PLUS 3.
           05  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1-USE SECTION.
           USE BEFORE REPORTING D1.
       D1-PARA.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       P1.
           OPEN OUTPUT RFILE.
           INITIATE RPT.
           GENERATE D1.
           GENERATE D1.
           GENERATE D1.
           TERMINATE RPT.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM NGTEST.
      *>--- test
      *> id: 1985-SR-XIII_3_16_3-1
      *> rules: [1985-SR-XIII.3.16.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.16.3 SR1 (THE NEXT GROUP CLAUSE). A refusal: the
      *> rule forbids line 16 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2284 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE LABEL RECORDS ARE OMITTED REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE WS-N.
       01  TYPE CONTROL FOOTING FINAL NEXT GROUP PLUS 1.
           05  TOT PIC 9(5) SUM WS-N.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5252_next_group_plus_1000_refused_at_85
      *> rules: [1985-SR-XIII.3.16.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5252. §1985:XIII.3.16.3 SR2: "Integer-1 and
      *> integer-2 must not exceed three significant digits in length."
      *> NEXT GROUP PLUS 1000 has four, so it is refused at 85
      *> (COBOL2284, line 25). From COBOL-2002 the bound is 9999 for a
      *> report not divided into pages (§2023:13.18.37.3 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5252C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5252CR.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1
               NEXT GROUP PLUS 1000.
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
      *> id: pb6025_relative_next_group_past_page_limit_85
      *> rules: [1985-SR-XIII.3.16.3-2, 1985-GR-XIII.3.10.8-6, 1985-GR-XIII.3.10.8-3]
      *> accept: [85]
      *>---
      *> kb/Work PB6025. ANSI X3.23-1985 bounds a relative NEXT GROUP
      *> integer only by 1985:XIII.3.16.3 SR2, "Integer-1 and integer-2
      *> must not exceed three significant digits in length"; the page
      *> limit bounds the ABSOLUTE integer of a body group
      *> (1985:XIII.3.10.8 GR5), and a relative one is absorbed by the
      *> final LINE-COUNTER setting rule 1985:XIII.3.10.8 GR6b: "If the
      *> sum is equal to or greater than the line number specified by
      *> the FOOTING phrase of the PAGE clause, then the RWCS places the
      *> line number specified by the FOOTING phrase of the PAGE clause
      *> into LINE-COUNTER". COBOL-2002 adds the page-limit bound (2002
      *> 13.16.35.2 SR1), so NEXT GROUP PLUS 50 under PAGE LIMIT 20 is
      *> legal at 85 only.
      *> DERIVATION. LAST DETAIL and FOOTING omitted: both 20
      *> (1985:XIII.3.8.4 GR2c). GENERATE 1: nothing yet on the page,
      *> LINE-COUNTER 0 < FIRST DETAIL 2, so the line is 2 (GR4b);
      *> 2 + 50 = 52 >= 20, so LINE-COUNTER = 20 (GR6b). GENERATE 2:
      *> 20 + 1 = 21 > 20 (GR3b), page advance, PAGE-COUNTER 2, the
      *> line is 2 again and LINE-COUNTER 20. Why it can fail: a
      *> compiler that applies the 2002 bound refuses it (COBOL2284);
      *> an engine that adds the 50 prints 052 or keeps page 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6025A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb6025a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-LC PIC 9(3).
       01  W-PC PIC 9(3).
       01  W-LC-E PIC ZZ9.
       01  W-PC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES FIRST DETAIL 2.
       01  D1 TYPE DETAIL LINE PLUS 1 NEXT GROUP PLUS 50.
           05  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE R1.
           GENERATE D1.
           MOVE LINE-COUNTER TO W-LC.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE W-LC TO W-LC-E
           MOVE W-PC TO W-PC-E
           DISPLAY "LC1 " W-LC-E " PC1 " W-PC-E.
           GENERATE D1.
           MOVE LINE-COUNTER TO W-LC.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE W-LC TO W-LC-E
           MOVE W-PC TO W-PC-E
           DISPLAY "LC2 " W-LC-E " PC2 " W-PC-E.
           TERMINATE R1.
           CLOSE PRTF.
           EXIT PROGRAM.
       END PROGRAM PB6025A.
      *>--- test
      *> id: g85_f01_06
      *> rules: [1985-SR-XIII.3.16.3-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.16.3 SR3 - with the PAGE clause omitted a relative
      *> NEXT GROUP clause may be specified in a report group: here in the
      *> report heading (NEXT GROUP PLUS 2) and in the detail (NEXT GROUP
      *> PLUS 3). The program must translate and run at 85.
      *> Without a PAGE clause the report heading's final LINE-COUNTER is
      *> its last line plus the NEXT GROUP integer (§1985:XIII.3.10.6 GR5
      *> b) and a body group starts on LINE-COUNTER plus its LINE integer
      *> (§1985:XIII.3.10.8 GR4d and leaves its last line plus the NEXT
      *> GROUP integer (GR6 f). A USE BEFORE REPORTING procedure runs just
      *> before its group is produced (§1985:XIII.4.9.4 GR4) and shows
      *> LINE-COUNTER. A compiler that refuses the relative NEXT GROUP, or
      *> ignores it, fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0106.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "G85F0106.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC                   PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1.
       01  RH1 TYPE IS REPORT HEADING
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS PLUS 2.
           05  COLUMN NUMBER IS 1 PIC XX VALUE "RH".
       01  DE1 TYPE IS DETAIL
           LINE NUMBER IS PLUS 1
           NEXT GROUP IS PLUS 3.
           05  COLUMN NUMBER IS 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH1 SECTION.
           USE BEFORE REPORTING RH1.
       U-RH1-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "RH LC " WS-LC-E.
       U-DE1 SECTION.
           USE BEFORE REPORTING DE1.
       U-DE1-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "DE LC " WS-LC-E.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE R1.
           GENERATE DE1.
           GENERATE DE1.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "END LC " WS-LC-E.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F0106.
