      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5242-next-page-reset-85
      *> rules: [FMT-13.18.37.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5242 - a 2002 report writer form, refused at 85
      *> with COBOL0900 and accepted from COBOL-2002.
      *> §1985:XIII.3.16.2 prints `NEXT GROUP IS {integer-1 | PLUS
      *> integer-2 | NEXT PAGE}`; ISO/IEC 1989:2002 Annex F.2 item 115:
      *> "WITH RESET phrase added to NEXT PAGE".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5242N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5242n.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DETAIL LINE PLUS 1
           NEXT GROUP NEXT PAGE WITH RESET.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb957_next_group_control
      *> rules: [GR-13.18.37.4-1, GR-13.18.37.4-2, GR-13.18.37.4-3, GR-13.18.37.4-4, GR-13.18.37.4-6, GR-14.9.16.4-4, FMT-13.18.37.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> THE NEXT GROUP CLAUSE AT A CONTROL BREAK, ON A REPORT HEADING ALONE ON ITS PAGE, AND BEFORE A
      *> TERMINATE (kb/Work PB957 — the clause was refused by name, COBOL0899, at every edition).
      *>
      *> THE RULES.
      *> §2023:13.18.37.4 GR1 — "The NEXT GROUP clause has no effect when it is specified in a control footing
      *>   that is at a level other than the highest level at which the control break is detected."
      *> GR3 c) — "If NEXT GROUP NEXT PAGE is specified, the report heading is printed on the first page of
      *>   the report as the only report group on that page and LINE-COUNTER is then set equal to zero";
      *>   §2023:14.9.16.4 GR4a — "an advance is made to the next physical page, and PAGE-COUNTER is either
      *>   incremented by 1 or, if the report heading's NEXT GROUP clause has the WITH RESET phrase, set to 1".
      *> GR4 a) — an absolute NEXT GROUP whose integer-1 LINE-COUNTER has already reached goes to a save
      *>   location with LINE-COUNTER set to FOOTING, and "will have no effect at all if a TERMINATE is next
      *>   executed for the report".
      *> GR4 b) — relative: integer-2 is added while the sum stays below FOOTING.
      *> §2023:14.9.46.4 GR3b — TERMINATE prints each control footing "as though a control break has been
      *>   sensed in the most major control data item", so only the MAJOR footing's clause applies there.
      *>
      *> THE PAGE: PAGE LIMIT 20, HEADING 1, FIRST DETAIL 3, LAST DETAIL 14, FOOTING 16; CONTROLS ARE
      *> WS-MAJ (level 0) WS-MIN (level 1). No page footing, so a page advance prints none.
      *> DERIVATION (LC = LINE-COUNTER, PC = PAGE-COUNTER; INITIATE: LC 0, PC 1).
      *>  GENERATE 1 (MAJ 1, MIN 1 — the first GENERATE):
      *>   RH    line 1 "RH"; GR3 c): the page ends there — form feed, PC set to 1 (WITH RESET), LC 0.
      *>   PH    line 1 "PH 1". DE first body group: FIRST DETAIL 3 "D03"; GR4 a) 3 < 10 so LC = 10.
      *>  GENERATE 2 (MAJ 1, MIN 2 — a break at level 1, which IS the highest level broken):
      *>   CF-N  fit 10 + 1 = 11 <= 16: "N11"; GR4 b) 11 + 3 = 14 < 16, LC 14.
      *>   DE    fit 14 + 1 = 15 > 14 FAILS: form feed, PC 2, PH "PH 2"; DE at FIRST DETAIL "D03"; LC 10.
      *>  GENERATE 3 (MAJ 2, MIN 1 — a break at level 0):
      *>   CF-N  is BELOW the break level: printed "N11" but GR1 — no effect, LC stays 11.
      *>   CF-J  the break level: "J12"; GR4 b) 12 + 2 = 14, LC 14. (Had CF-N's clause applied: "J15".)
      *>   DE    15 > 14: form feed, PC 3, "PH 3", "D03", LC 10.
      *>  GENERATE 4 (no break): DE fit 11 <= 14 -> "D11"; GR4 a): 11 is NOT less than 10, so 10 goes to
      *>   the save location and LC = FOOTING 16.
      *>  TERMINATE: GR4 a) — no effect at all: LC is 11 again. CF-N "N12" (below the most major level, no
      *>   effect); CF-J "J13". (Had the save location stood, CF-N's fit test 16 + 1 > 16 would have
      *>   advanced the page first.)
      *>  AT COBOL-85 (kb/Work PB5245; the twin pb957_next_group_control_85, PB5242): §1985:XIII.3.10.8
      *>   GR3 has no such rule — the control footings TERMINATE produces (§1985:XIII.4.7.4 GR1) are body groups,
      *>   and after a page advance the saved integer goes into LINE-COUNTER. So the saved 10 stands: CF-N's fit
      *>   test 16 + 1 > 16 fails, the page advances (PC 4, "PH 4"), LC becomes 10, "N11", then CF-J "J12".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NGC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb957ngc.txt".
           SELECT CHK ASSIGN TO "pb957ngc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-CT.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-MAJ  PIC 9     VALUE 1.
       01  WS-MIN  PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-CT CONTROLS ARE WS-MAJ WS-MIN
                PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 14 FOOTING 16.
       01  RH-G TYPE RH NEXT GROUP NEXT PAGE WITH RESET.
           02  LINE 1.
               03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH-G TYPE PH.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "PH".
               03  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  DE-G TYPE DE NEXT GROUP 10.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "D".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  CF-N TYPE CF WS-MIN NEXT GROUP PLUS 3.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "N".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  CF-J TYPE CF WS-MAJ NEXT GROUP PLUS 2.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "J".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-CT.
           GENERATE DE-G.
           MOVE 2 TO WS-MIN.
           GENERATE DE-G.
           MOVE 2 TO WS-MAJ.
           MOVE 1 TO WS-MIN.
           GENERATE DE-G.
           GENERATE DE-G.
           TERMINATE R-CT.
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
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN CHK-REC = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "---- PAGE ----"
                   MOVE 0 TO WS-LN
               WHEN CHK-REC = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:4) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB957NGC.
      *>--- test
      *> id: pb957_next_group_control_85
      *> rules: [GR-13.18.37.4-1, GR-13.18.37.4-2, GR-13.18.37.4-3, GR-13.18.37.4-4, GR-13.18.37.4-6, GR-14.9.16.4-4, FMT-13.18.37.2, 1985-GR-XIII.3.10.2-p10]
      *> accept: [85]
      *>---
      *> THE NEXT GROUP CLAUSE AT A CONTROL BREAK, ON A REPORT HEADING ALONE ON ITS PAGE, AND BEFORE A
      *> TERMINATE (kb/Work PB957 — the clause was refused by name, COBOL0899, at every edition).
      *> THE COBOL-85 TWIN of pb957_next_group_control (kb/Work PB5242, PB5245). WITH RESET is a
      *>   2002 phrase (refused at 85, pb5242-next-page-reset-85), so the report heading's NEXT
      *>   GROUP NEXT PAGE is written without it: the page advance after it increments PAGE-COUNTER
      *>   (§1985:XIII.3.5.5 GR5, "PAGE-COUNTER is automatically incremented by one each time the
      *>   report writer control system executes a page advance"), so each PH below shows one more
      *>   than the derivation's PC ("PH 2" .. "PH 5"); every LINE-COUNTER value is the same.
      *>
      *> THE RULES.
      *> §2023:13.18.37.4 GR1 — "The NEXT GROUP clause has no effect when it is specified in a control footing
      *>   that is at a level other than the highest level at which the control break is detected."
      *> GR3 c) — "If NEXT GROUP NEXT PAGE is specified, the report heading is printed on the first page of
      *>   the report as the only report group on that page and LINE-COUNTER is then set equal to zero";
      *>   §2023:14.9.16.4 GR4a — "an advance is made to the next physical page, and PAGE-COUNTER is either
      *>   incremented by 1 or, if the report heading's NEXT GROUP clause has the WITH RESET phrase, set to 1".
      *> GR4 a) — an absolute NEXT GROUP whose integer-1 LINE-COUNTER has already reached goes to a save
      *>   location with LINE-COUNTER set to FOOTING, and "will have no effect at all if a TERMINATE is next
      *>   executed for the report".
      *> GR4 b) — relative: integer-2 is added while the sum stays below FOOTING.
      *> §2023:14.9.46.4 GR3b — TERMINATE prints each control footing "as though a control break has been
      *>   sensed in the most major control data item", so only the MAJOR footing's clause applies there.
      *>
      *> THE PAGE: PAGE LIMIT 20, HEADING 1, FIRST DETAIL 3, LAST DETAIL 14, FOOTING 16; CONTROLS ARE
      *> WS-MAJ (level 0) WS-MIN (level 1). No page footing, so a page advance prints none.
      *> DERIVATION (LC = LINE-COUNTER, PC = PAGE-COUNTER; INITIATE: LC 0, PC 1).
      *>  GENERATE 1 (MAJ 1, MIN 1 — the first GENERATE):
      *>   RH    line 1 "RH"; GR3 c): the page ends there — form feed, PC set to 1 (WITH RESET), LC 0.
      *>   PH    line 1 "PH 1". DE first body group: FIRST DETAIL 3 "D03"; GR4 a) 3 < 10 so LC = 10.
      *>  GENERATE 2 (MAJ 1, MIN 2 — a break at level 1, which IS the highest level broken):
      *>   CF-N  fit 10 + 1 = 11 <= 16: "N11"; GR4 b) 11 + 3 = 14 < 16, LC 14.
      *>   DE    fit 14 + 1 = 15 > 14 FAILS: form feed, PC 2, PH "PH 2"; DE at FIRST DETAIL "D03"; LC 10.
      *>  GENERATE 3 (MAJ 2, MIN 1 — a break at level 0):
      *>   CF-N  is BELOW the break level: printed "N11" but GR1 — no effect, LC stays 11.
      *>   CF-J  the break level: "J12"; GR4 b) 12 + 2 = 14, LC 14. (Had CF-N's clause applied: "J15".)
      *>   DE    15 > 14: form feed, PC 3, "PH 3", "D03", LC 10.
      *>  GENERATE 4 (no break): DE fit 11 <= 14 -> "D11"; GR4 a): 11 is NOT less than 10, so 10 goes to
      *>   the save location and LC = FOOTING 16.
      *>  TERMINATE: GR4 a) — no effect at all: LC is 11 again. CF-N "N12" (below the most major level, no
      *>   effect); CF-J "J13". (Had the save location stood, CF-N's fit test 16 + 1 > 16 would have
      *>   advanced the page first.)
      *>  AT COBOL-85 (kb/Work PB5245; this program, PB5242): §1985:XIII.3.10.8
      *>   GR3 has no such rule — the control footings TERMINATE produces (§1985:XIII.4.7.4 GR1) are body groups,
      *>   and after a page advance the saved integer goes into LINE-COUNTER. So the saved 10 stands: CF-N's fit
      *>   test 16 + 1 > 16 fails, the page advances (PC 4, "PH 4"), LC becomes 10, "N11", then CF-J "J12".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957N85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb957n85.txt".
           SELECT CHK ASSIGN TO "pb957n85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-CT.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-MAJ  PIC 9     VALUE 1.
       01  WS-MIN  PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-CT CONTROLS ARE WS-MAJ WS-MIN
                PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 14 FOOTING 16.
       01  RH-G TYPE RH NEXT GROUP NEXT PAGE.
           02  LINE 1.
               03  COLUMN 1 PIC X(2) VALUE "RH".
       01  PH-G TYPE PH.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(2) VALUE "PH".
               03  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  DE-G TYPE DE NEXT GROUP 10.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "D".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  CF-N TYPE CF WS-MIN NEXT GROUP PLUS 3.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "N".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       01  CF-J TYPE CF WS-MAJ NEXT GROUP PLUS 2.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "J".
               03  COLUMN 2 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-CT.
           GENERATE DE-G.
           MOVE 2 TO WS-MIN.
           GENERATE DE-G.
           MOVE 2 TO WS-MAJ.
           MOVE 1 TO WS-MIN.
           GENERATE DE-G.
           GENERATE DE-G.
           TERMINATE R-CT.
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
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN CHK-REC = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "---- PAGE ----"
                   MOVE 0 TO WS-LN
               WHEN CHK-REC = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           MOVE WS-LN TO WS-LN-E
           DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:4) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB957N85.
      *>--- test
      *> id: pb5245_terminate_saved_next_group
      *> rules: [GR-13.18.37.4-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5245 - a saved absolute NEXT GROUP integer and the control footings TERMINATE produces. §2023:13.18.37.4 GR4a (cite.py: OK;
      *> the 2002 text, 13.16.35.3 GR4 a), the same): the integer placed in the save location "will have no effect at all if a TERMINATE is next
      *> executed for the report". §1985:XIII.3.10.8 GR3 (cite.py: OK): after a page advance the report writer control system "moves the saved
      *> next group integer into LINE-COUNTER, resets saved next group integer to zero, and reapplies fit test rule 3a", and §1985:XIII.4.7.4
      *> GR1 (cite.py: OK) has TERMINATE "produce all the control footing report groups": body groups, so they meet the saved integer.
      *> DERIVATION. PAGE LIMIT 20, HEADING 1, FIRST DETAIL 5, LAST DETAIL 12, FOOTING 16. GENERATE 1 prints ITEM on line 5 (the first body
      *> group is exempt from the fit test) and NEXT GROUP 10 takes LINE-COUNTER from 5 to 10. GENERATE 2: 10 + 1 = 11 does not pass LAST
      *> DETAIL 12, so ITEM prints on line 11, and NEXT GROUP 10 finds LINE-COUNTER 11 not below 10, so 10 is saved and LINE-COUNTER becomes
      *> FOOTING, 16. TERMINATE, the footing TOTAL (LINE PLUS 1):
      *>   COBOL-2002 and later: the saved integer is discarded and LINE-COUNTER restored to 11, so TOTAL fits (12 does not pass FOOTING 16)
      *>   and prints on line 12 of page 1: PAGE-COUNTER 1, LINE-COUNTER 12.
      *>   COBOL-85: LINE-COUNTER 16 + 1 = 17 passes FOOTING 16, the page advances (PAGE-COUNTER 2), the saved 10 goes into LINE-COUNTER and
      *>   the fit test is reapplied (10 + 1 = 11 fits): TOTAL prints on line 11 of page 2: PAGE-COUNTER 2, LINE-COUNTER 11.
      *> Each leg can fail: a TERMINATE that discards the saved integer at COBOL-85, or keeps it from 2002 on, changes both numbers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5245T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5245T.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-P    PIC 99    VALUE 0.
       01  WS-L    PIC 99    VALUE 0.
       01  WS-P-E PIC Z9.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL PAGE LIMIT IS 20 LINES HEADING 1
           FIRST DETAIL 5 LAST DETAIL 12 FOOTING 16.
       01  DL TYPE IS DETAIL LINE PLUS 1 NEXT GROUP 10.
           05  COLUMN 1 PIC X(4) VALUE "ITEM".
       01  CFF TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "TOTAL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DL.
           GENERATE DL.
           TERMINATE RPT.
           MOVE PAGE-COUNTER OF RPT TO WS-P.
           MOVE LINE-COUNTER OF RPT TO WS-L.
           MOVE WS-P TO WS-P-E
           MOVE WS-L TO WS-L-E
           DISPLAY "PAGE " WS-P-E " LINE " WS-L-E.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM PB5245T.
      *>--- test
      *> id: pb5823_saved_next_group_fit_test
      *> rules: [GR-13.18.37.4-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5823 - the group after a saved absolute NEXT GROUP integer. §2023:13.18.37.4 GR4a (cite.py: OK; the 2002 text,
      *> 13.16.35.3 GR4 a), the same): LINE-COUNTER is set to FOOTING, "causing a page advance to take place just before any other
      *> non-dummy body group is printed". §1985:XIII.3.10.8 GR3b (cite.py: OK): "If a body group has been presented on the page to which the
      *> report is currently positioned, the RWCS computes a trial sum in a work location", and "If the trial sum is not greater than the body
      *> group's lower limit integer, then the report group is presented on the current page"; only "If no body group has yet been presented on
      *> the page" does the RWCS read the saved integer (§1985:XIII.3.10.8 GR3b second paragraph), and §1985:XIII.3.10.8 GR4b (cite.py: OK)
      *> puts the group on "the line that is obtained by adding the content of LINE-COUNTER and the integer of the first LINE NUMBER clause".
      *> DERIVATION. PAGE LIMIT 15, HEADING 1, FIRST DETAIL 3, LAST DETAIL 10, FOOTING 12. DE-A is LINE PLUS 1 NEXT GROUP 8.
      *> GENERATE 1: DE-A prints on line 3 (FIRST DETAIL); NEXT GROUP 8 against line 3: LINE-COUNTER becomes 8. GENERATE 2: 8 + 1 = 9 does not
      *> pass LAST DETAIL 10, DE-A prints on line 9; its NEXT GROUP 8 is not above line 9, so 8 goes into the save location and LINE-COUNTER
      *> is FOOTING, 12. The control K changes to 2: the control footing CF-K is LINE PLUS 0 and prints first (the break).
      *>   COBOL-85: a body group is on page 1, so the trial sum 12 + 0 = 12 is not greater than FOOTING 12 and CF-K prints on page 1, line 12
      *>   (LINE-COUNTER 12). DE-A (LINE PLUS 1) then has trial sum 13, which passes LAST DETAIL 10: the page advances (PAGE-COUNTER 2), the saved
      *>   8 goes into LINE-COUNTER and DE-A prints on line 9; its NEXT GROUP 8 saves 8 again and LINE-COUNTER is 12. TERMINATE: the
      *>   control footing CF-K (LINE PLUS 0) fits on line 12 of page 2: PAGE-COUNTER 2, LINE-COUNTER 12.
      *>   COBOL-2002 and later: the saved integer forces the page advance before CF-K, which prints on line 9 of page 2 (saved 8 + 1), and DE-A
      *>   follows on line 10; the TERMINATE footing discards the saved integer. PAGE-COUNTER 2, LINE-COUNTER 10.
      *> The program shows PAGE-COUNTER and LINE-COUNTER after each statement. Each leg can fail: a forced advance at COBOL-85 or a footing
      *> that stays on page 1 from 2002 on changes the fourth line (the page the TERMINATE footing lands on: 3 against 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5823T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5823T.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9     VALUE 1.
       01  WS-LC   PIC 99.
       01  WS-PC   PIC 99.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RP CONTROL IS WS-K
                PAGE LIMIT 15 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 10 FOOTING 12.
       01  DE-A TYPE DE LINE PLUS 1 NEXT GROUP 8.
           02  COLUMN 1 PIC XX VALUE "DA".
           02  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
       01  CF-K TYPE CF WS-K LINE PLUS 0.
           02  COLUMN 10 PIC XX VALUE "CF".
           02  COLUMN 13 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRT.
           INITIATE RP.
           GENERATE DE-A. PERFORM SHOW.
           GENERATE DE-A. PERFORM SHOW.
           MOVE 2 TO WS-K.
           GENERATE DE-A. PERFORM SHOW.
           TERMINATE RP. PERFORM SHOW.
           CLOSE PRT.
           EXIT PROGRAM.
       SHOW.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "PC " WS-PC-E " LC " WS-LC-E.
       END PROGRAM PB5823T.
      *>--- test
      *> id: pb5079-next-group-without-line
      *> rules: [SR-13.18.37.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.16.3 SR1: "A report group entry must not contain a NEXT GROUP clause unless the description of that
      *> report group contains at least one LINE NUMBER clause." (cite.py: OK). The control footing has NEXT GROUP PLUS 1 and no LINE NUMBER
      *> clause anywhere in its description. COBOL-2002 and later have no such rule.
      *> conformance:pb5079-next-group-without-line-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079BN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079BN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 999 VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING FINAL NEXT GROUP PLUS 1.
           05  CF-T PIC 999 SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-next-group-without-line-legal
      *> rules: [SR-13.18.37.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.16.3 SR1: "A report group entry must not contain a NEXT GROUP clause unless the description of that
      *> report group contains at least one LINE NUMBER clause." (cite.py: OK). The control footing has NEXT GROUP PLUS 1 and no LINE NUMBER
      *> clause anywhere in its description. COBOL-2002 and later have no such rule.
      *> conformance:pb5079-next-group-without-line is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079BL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079BL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 999 VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING FINAL NEXT GROUP PLUS 1.
           05  CF-T PIC 999 SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5079BL.
      *>--- test
      *> id: pb957-next-group-in-page-heading
      *> rules: [SR-13.18.37.3-4]
      *> portable: unverified
      *>---
      *> A NEXT GROUP CLAUSE IN A PAGE HEADING (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR4: "The NEXT GROUP clause shall not be specified in a page
      *> heading or report footing."
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NPH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957nph.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES.
       01  PHG TYPE PH NEXT GROUP PLUS 1.
           02  LINE 1.
               03  COLUMN 1 PIC X VALUE "H".
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
      *>--- test
      *> id: pb957-next-group-next-page-in-page-footing
      *> rules: [SR-13.18.37.3-5]
      *> portable: unverified
      *>---
      *> NEXT GROUP NEXT PAGE IN A PAGE FOOTING (kb/Work PB957).
      *> ISO/IEC 1989:2023 §2023:13.18.37.3 SR5: "The NEXT PAGE phrase shall not be specified in a page
      *> footing."
      *> Drawn on COBOL2284 (report-next-group-clause-rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB957NPF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb957npf.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES FOOTING 18.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "X".
       01  PFG TYPE PF NEXT GROUP NEXT PAGE.
           02  LINE 19.
               03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE PRTF
           STOP RUN.
