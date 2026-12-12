      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1295_report_sum_groups_then_reset_rounded
      *> rules: [FMT-13.18.54.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1295 - the LEGAL side of ISO 13.18.54.2: the SUM clause is the repeated SUM group followed by ONE RESET phrase and ONE
      *> rounded-phrase. conformance:negative/pb1295-sum-*-between-groups are the refused side. cite.py: OK  13.18.54.2
      *> 13.18.54.3 SR1: "The whole clause is referred to as a SUM clause even though the SUM keyword may appear more than once."
      *> Nothing here is newer than COBOL-85.
      *> DERIVATION. The two SUM groups are two addends of one counter (13.18.54.4 GR1, GR3): WS-A 2 + WS-B 3 = 5 is added at each GENERATE, and
      *> RESET ON FINAL resets only at the end of the report, so the running total printed after the first GENERATE is 05 and after the second
      *> 10. The two details print on the first two lines of the page (FIRST DETAIL defaults to 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1295P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1295P.TXT".
           SELECT CHK ASSIGN TO "PB1295P.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A PIC 9 VALUE 2.
       01  WS-B PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 99 SUM WS-A SUM WS-B RESET ON FINAL ROUNDED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:4) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1295P.
      *>--- test
      *> id: pb5242-sum-forms-85
      *> rules: [FMT-13.18.54.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5242 - a 2002 report writer form, refused at 85
      *> with COBOL0900 and accepted from COBOL-2002.
      *> §1985:XIII.3.19.2 prints `{SUM {identifier-1}... [UPON {data-
      *> name-1}...]}... [RESET ON {data-name-2 | FINAL}]`: no OF, no
      *> ROUNDED and no expression addend; ISO/IEC 1989:2002 13.16.52.1
      *> adds them. WN + 1 below is an arithmetic expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5242S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5242s.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL
           PAGE LIMIT IS 10 LINES.
       01  DA TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC 9(5) SUM WN + 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb1296_sum_counter_digits_85
      *> rules: [GR-13.18.54.4-1, GR-13.18.54.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB1296 - a sum counter's capacity is the digit count of
      *> its entry's PICTURE, category by category, and an addition past
      *> it is a size error whose printable item is filled with spaces.
      *>
      *> "The number of decimal digits in the sum counter, both integral
      *> and fractional, is derived from the corresponding number of
      *> digits, excluding insertion editing characters, in the PICTURE
      *> clause of the entry containing the SUM clause."
      *>   cite.py: OK  §2023:13.18.54.4 GR1  (General rules)
      *> "Each addition is tested for size error; if a size error
      *> occurs, the EC-REPORT-SUM-SIZE exception condition is set to
      *> exist."
      *>   cite.py: OK  §2023:13.18.54.4 GR3  (General rules)
      *> "If the associated size error indicator is set, an
      *> EC-REPORT-SUM-SIZE exception condition is set to exist and the
      *> printable item is filled with spaces."
      *>   cite.py: OK  §2023:13.18.54.4 GR4  (General rules)
      *>
      *> DERIVATION. Two GENERATEs each add WS-K = 60, total 120.
      *> ZZ9, Z(3) and $$$9 are three-digit counters (every digit
      *> position, not only the 9s): 120, 120, $120. 9,999 is four
      *> digits (the comma is an insertion character): 0,120. X(4) is a
      *> four-digit counter moved as an unsigned integer: 0120. XXBX is
      *> three (B is an insertion character): 120 edited to "12 0".
      *> 99 is two digits: 60 + 60 = 120 is a size error. From 2002 the
      *> item is then spaces; at COBOL-85 (kb/Work PB5248) there is no
      *> size error indicator, §1985:XIII.3.19.4 GR4 moves the counter to
      *> the item and its content after an overflow is undefined, so the
      *> program does not display that item (columns 29 to 32). Fails with
      *> spaces in the first four items if the capacity counts only the
      *> 9 symbols (ZZ9 read as one digit).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1296T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1296t.txt".
           SELECT CHK ASSIGN TO "pb1296t.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 99    VALUE 60.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(45) VALUE SPACES.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  DE-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CF-F TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC ZZ9 SUM WS-K.
               03  COLUMN 5  PIC Z(3) SUM WS-K.
               03  COLUMN 9  PIC $$$9 SUM WS-K.
               03  COLUMN 14 PIC 9,999 SUM WS-K.
               03  COLUMN 20 PIC X(4) SUM WS-K.
               03  COLUMN 25 PIC XXBX SUM WS-K.
               03  COLUMN 30 PIC 99 SUM WS-K.
               03  COLUMN 33 PIC X VALUE "|".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           GENERATE DE-1.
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
           IF WS-LINE NOT = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:28)
                   WS-LINE(33:1) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB1296T.
      *>--- test
      *> id: pb1297_sum_reset_level_upon_85
      *> rules: [GR-13.18.54.4-2, GR-13.18.54.4-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1297 - a RESET ON counter resets at the end of its
      *> LEVEL's control footing even when no control footing is
      *> declared for that level; a detail named twice in an UPON
      *> phrase is added twice; and a counter printed in a page footing
      *> resets at the end of that page footing.
      *>
      *> "Subsequently, the sum counter is reset to zero and the size
      *> error indicator is unset at the end of the processing of the
      *> report group in which it is printed or, if the RESET phrase is
      *> specified, at the end of the processing of the control footing
      *> for the specified level of control. If no such control footing
      *> is defined, it is assumed to be present and to consist of a
      *> 01-level entry alone."
      *>   cite.py: OK  §2023:13.18.54.4 GR2  (General rules)
      *> "When a GENERATE statement for such a detail is executed, the
      *> adding takes place as many times as data-name-2 appears in the
      *> UPON phrase."
      *>   cite.py: OK  §2023:13.18.54.4 GR7c.2  (General rules)
      *>
      *> DERIVATION, report R-A (CONTROLS FINAL WS-C, no control footing
      *> declared at all). (C,K) = (1,1) (1,2) (2,3) (2,4). Column 3 is
      *> RESET ON WS-C: the 1 -> 2 break processes the assumed CF WS-C
      *> before the breaking GENERATE's addition, so it restarts: 01 03
      *> 03 07. Column 6 is RESET ON FINAL: 01 03 06 10. Column 9 is
      *> UPON DE-A DE-A with no RESET phrase: each GENERATE adds K
      *> twice, and the counter resets at the end of DE-A, the group it
      *> prints in: 02 04 06 08. Fails with column 3 "06" / "10" on the
      *> last two lines if the WS-C level resets only through a declared
      *> control footing, or with column 9 "01 02 03 04" if a repeated
      *> UPON detail adds once.
      *> DERIVATION, report R-B (PAGE LIMIT 6, LAST DETAIL 3, FOOTING
      *> 4, page footing on line 5 - the line after FOOTING, 13.18.57.4 GR7 e) - printing SUM WS-P). Each GENERATE
      *> adds 1 before its detail prints; the 4th GENERATE's page fit
      *> test fails after its addition, so page 1's footing shows 04
      *> and the counter resets at the end of that page footing; the
      *> 5th adds 1, so the last page's footing shows 01. Fails with
      *> "PT=05" if a page footing never resets its own counters.
      *> Only non-blank lines are displayed, with their page line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1297T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRA ASSIGN TO "pb1297a.txt".
           SELECT PRB ASSIGN TO "pb1297b.txt".
           SELECT CHA ASSIGN TO "pb1297a.txt".
           SELECT CHB ASSIGN TO "pb1297b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRA REPORT IS R-A.
       FD  PRB REPORT IS R-B.
       FD  CHA.
       01  CHA-REC PIC X.
       FD  CHB.
       01  CHB-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-C    PIC 9     VALUE 1.
       01  WS-K    PIC 9     VALUE 0.
       01  WS-P    PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-B    PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-A CONTROLS ARE FINAL WS-C PAGE LIMIT IS 20 LINES.
       01  DE-A TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 SOURCE WS-C.
           03  COLUMN 3 PIC 99 SUM WS-K RESET ON WS-C.
           03  COLUMN 6 PIC 99 SUM WS-K RESET ON FINAL.
           03  COLUMN 9 PIC 99 SUM WS-K UPON DE-A DE-A.
       RD  R-B PAGE LIMIT IS 6 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 3 FOOTING 4.
       01  DE-B TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  PF-B TYPE PF LINE 5.
           03  COLUMN 1 PIC X(3) VALUE "PT=".
           03  COLUMN 4 PIC 99 SUM WS-P.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRA.
           INITIATE R-A.
           MOVE 1 TO WS-C MOVE 1 TO WS-K GENERATE DE-A.
           MOVE 1 TO WS-C MOVE 2 TO WS-K GENERATE DE-A.
           MOVE 2 TO WS-C MOVE 3 TO WS-K GENERATE DE-A.
           MOVE 2 TO WS-C MOVE 4 TO WS-K GENERATE DE-A.
           TERMINATE R-A.
           CLOSE PRA.
           OPEN OUTPUT PRB.
           INITIATE R-B.
           GENERATE DE-B.
           GENERATE DE-B.
           GENERATE DE-B.
           GENERATE DE-B.
           GENERATE DE-B.
           TERMINATE R-B.
           CLOSE PRB.
           DISPLAY "R-A".
           OPEN INPUT CHA.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHA
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHA-REC TO WS-B PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHA.
           PERFORM END-FILE.
           DISPLAY "R-B".
           MOVE "N" TO WS-EOF.
           OPEN INPUT CHB.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHB
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE CHB-REC TO WS-B PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHB.
           PERFORM END-FILE.
           GOBACK.
       TAKE-BYTE.
           IF WS-B = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF WS-B = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   DISPLAY "(page)"
                   MOVE 0 TO WS-LN
               ELSE
                   IF WS-B NOT = SYM-X0D
                       ADD 1 TO WS-I
                       MOVE WS-B TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:10) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END-FILE.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           MOVE 0 TO WS-LN.
       END PROGRAM PB1297T.
      *>--- test
      *> id: pb5643_sum_size_error_raise_time
      *> rules: [GR-13.18.54.4-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5643 - when a size error in a SUM addition raises EC-REPORT-SUM-SIZE. §2023:13.18.54.4 GR3 (cite.py: OK; the 2014 text,
      *> 13.18.54.3 GR3, the same): "Each addition is tested for size error; if a size error occurs, the EC-REPORT-SUM-SIZE exception
      *> condition is set to exist". §2002:13.16.52.3 GR3 (cite.py: OK): "if a size error occurs, the associated size error indicator is set"
      *> and nothing more; its GR4 (cite.py: OK): "If the associated size error indicator is set, an EC-REPORT-SUM-SIZE exception condition is
      *> set to exist and the printable item is filled with spaces", when the entry is presented.
      *> DERIVATION. The counter S1 is PIC 9. GENERATE with WS-B 5 adds 5; GENERATE with WS-B 6 adds 6, a total of 11 that does not fit one
      *> digit: a size error. The condition is fatal and checked (>>TURN), so the declarative runs and the run unit ends after it.
      *>   COBOL-2014 and later: the condition exists at the second GENERATE's addition: the declarative shows RAISED 1 and GEN2 DONE is never reached.
      *>   COBOL-2002: the second GENERATE only sets the indicator (GEN2 DONE), and TERMINATE presents the control footing, whose entry S1 holds
      *>   the indicator: RAISED 1 follows, and TERM DONE is never reached.
      *> Each leg can fail: a raise at the addition in 2002 loses GEN2 DONE; no raise at the addition from 2014 shows GEN2 DONE.
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5643T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5643T.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-B    PIC 9     VALUE 0.
       01  WS-N    PIC 9     VALUE 0.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-B.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  S1 COLUMN 1 PIC 9 SUM WS-B.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-SUM-SIZE.
       H-P.
           ADD 1 TO WS-N
           DISPLAY "RAISED " WS-N.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE 5 TO WS-B. GENERATE DL.
           DISPLAY "GEN1 DONE"
           MOVE 6 TO WS-B. GENERATE DL.
           DISPLAY "GEN2 DONE"
           TERMINATE R.
           DISPLAY "TERM DONE"
           CLOSE PRT.
           GOBACK.
       END PROGRAM PB5643T.
      *>--- test
      *> id: pb5248_sum_size_error_presentation
      *> rules: [GR-13.18.54.4-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5248 - a SUM counter that took a size error, presented. §2023:13.18.54.4 GR4 (cite.py: OK; the 2002 text, 13.16.52.3 GR4, the
      *> same): "If the associated size error indicator is set, an EC-REPORT-SUM-SIZE exception condition is set to exist and the printable
      *> item is filled with spaces". §1985:XIII.3.19.4 GR4 (cite.py: OK) has no size error indicator: "the sum counter serves as a source
      *> data item. The report writer control system moves the data contained in the sum counter, according to the rules of the MOVE
      *> statement, to the printable item for presentation."
      *> DERIVATION. The counter S1 is PIC 9. GENERATE with WS-B 5 adds 5 (a counter of 5); GENERATE with WS-B 6 adds 6, a total of 11 that does
      *> not fit one digit: a size error. TERMINATE prints the control footing, whose column 1 is the counter.
      *>   COBOL-2002 and later: the indicator is set, so column 1 is a space (no exception is checked, the item is filled).
      *>   COBOL-85: the counter's content after the overflow is undefined, but it is MOVEd to the item, so column 1 is a digit.
      *> The test reads the three lines back (each ends in a line terminator, the empty one too) and says whether column 1 holds a digit or a space, so it states only what the standard states.
      *> Each leg can fail: spaces at COBOL-85 or a digit from 2002 on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5248S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5248S.TXT".
           SELECT CHK ASSIGN TO "PB5248S.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-B    PIC 9     VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-B.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  S1 COLUMN 1 PIC 9 SUM WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE 5 TO WS-B. GENERATE DL.
           MOVE 6 TO WS-B. GENERATE DL.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           EXIT PROGRAM.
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
           ADD 1 TO WS-LN
           IF WS-LINE(1:1) IS NUMERIC
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " DIGIT"
           ELSE
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " SPACE"
           END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
       END PROGRAM PB5248S.
      *>--- test
      *> id: pb5249_generate_report_name_sum_upon
      *> rules: [GR-14.9.16.4-2, GR-13.18.54.4-7]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5249 - GENERATE report-name and a SUM ... UPON detail-name subtotal. §1985:XIII.3.20.4 GR11 (cite.py: OK): "When the description
      *> of a report includes exactly one detail report group, the detail-related processing that the report writer control system executes in
      *> response to a GENERATE report-name statement is described in paragraphs 11a through 11e ... These steps are performed as though a
      *> GENERATE data-name statement were being executed", and step 11a is "any subtotalling that has been designated for the detail report
      *> group". §2023:14.9.16.4 GR2 (cite.py: OK): GENERATE report-name-1 "results in the same processing as for a GENERATE data-name statement
      *> for the same report, except that no detail is printed". The report has ONE detail, DE-1, so the statement is its GENERATE without
      *> the printing; the 2023 text names no detail for a report with several, and this report has not.
      *> DERIVATION. S-UP is SUM WS-AMT UPON DE-1 and S-ALL is SUM WS-AMT WS-AMT (no UPON: every GENERATE adds, GR7 c) 1). WS-AMT 1.5, GENERATE R1:
      *> S-UP 1.5 (the subtotal for the one detail), S-ALL 3.0. WS-AMT -0.5, GENERATE DE-1: S-UP 1.0, S-ALL 2.0 (3.0 + 2 x -0.5).
      *> Each leg can fail: a GENERATE report-name that skips the UPON subtotal leaves S-UP 0.0 and -0.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5249U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5249U.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9  VALUE 1.
       01  WS-AMT  PIC S9V9 VALUE 0.
       01  WS-D    PIC -999.9.
       01  WS-E    PIC -999.9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE WS-KEY.
       01  DE-1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC -9.9 SOURCE IS WS-AMT.
       01  CF-K TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           02  S-UP  COLUMN 1  PIC -999.9 SUM WS-AMT UPON DE-1.
           02  S-ALL COLUMN 10 PIC -999.9 SUM WS-AMT WS-AMT.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 1.5 TO WS-AMT.
           GENERATE R1.
           MOVE S-UP TO WS-D.
           MOVE S-ALL TO WS-E.
           DISPLAY "AFTER GEN R1 UP=" WS-D " ALL=" WS-E.
           MOVE -0.5 TO WS-AMT.
           GENERATE DE-1.
           MOVE S-UP TO WS-D.
           MOVE S-ALL TO WS-E.
           DISPLAY "AFTER GEN DE1 UP=" WS-D " ALL=" WS-E.
           TERMINATE R1.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM PB5249U.
      *>--- test
      *> id: pb5337_generate_report_name_sums_detail_entry
      *> rules: [GR-14.9.16.4-2, GR-13.18.54.4-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5337 - the sole detail a GENERATE report-name PROCESSES adds its entries into the SUM counters that name them.
      *> §2023:14.9.16.4 GR2 (cite.py: OK): summary reporting is "the same processing as for a GENERATE data-name statement for the
      *> same report, except that no detail is printed", and §2023:13.18.54.4 GR7a (cite.py: OK): "adding takes place when the
      *> report group description containing data-name-1 is processed". The detail is processed, so the addition takes place;
      *> the USE BEFORE REPORTING procedure runs first and may compute the entry's source (the order of BeginGroup, kb/Work PB5127).
      *> (Refused at 85: §1985:XIII.3.19.3 SR1, "If identifier-1 is defined in the Report Section, identifier-1 must reference a
      *> sum counter".)
      *> DERIVATION. S-D is SUM D-AMT, D-AMT the detail's SOURCE WS-AMT; the procedure doubles WS-IN into WS-AMT. WS-IN 1.5,
      *> GENERATE R1: the procedure sets WS-AMT 3.0, D-AMT adds 3.0, S-D 3.0, nothing printed. WS-IN 0.5, GENERATE DE-1: WS-AMT 1.0,
      *> S-D 4.0. TERMINATE prints the footing.
      *> Each leg can fail: an engine that does not process the detail on GENERATE R1 shows S-D 000.0 and then 001.0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5337D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5337D.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-KEY   PIC 9    VALUE 1.
       01  WS-IN    PIC S9V9 VALUE 0.
       01  WS-AMT   PIC S9V9 VALUE 0.
       01  WS-D     PIC -999.9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE WS-KEY.
       01  DE-1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  D-AMT COLUMN 1 PIC S9V9 SOURCE IS WS-AMT.
       01  CF-K TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           02  S-D   COLUMN 1  PIC -999.9 SUM D-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DE-1-USE SECTION.
           USE BEFORE REPORTING DE-1.
       DE-1-USE-P.
           COMPUTE WS-AMT = WS-IN * 2.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 1.5 TO WS-IN.
           GENERATE R1.
           MOVE S-D TO WS-D.
           DISPLAY "AFTER GEN R1 SD=" WS-D.
           MOVE 0.5 TO WS-IN.
           GENERATE DE-1.
           MOVE S-D TO WS-D.
           DISPLAY "AFTER GEN DE1 SD=" WS-D.
           TERMINATE R1.
           CLOSE PRT.
           GOBACK.
       END PROGRAM PB5337D.
      *>--- test
      *> id: pb883_report_sum_expression
      *> rules: [SR-13.18.54.3-1, SR-13.18.54.3-6, GR-13.18.54.4-1, GR-13.18.54.4-3, GR-13.18.54.4-7, GR-13.18.54.4-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ⛔ arithmetic-expression-1 IS A SUM ADDEND FORM, AND THE SUM CLAUSE HAS A ROUNDED PHRASE (kb/Work PB883).
      *> ISO 13.18.54.2's general format (PDF p487 rendered) writes
      *>     { SUM OF { data-name-1 | identifier-1 | arithmetic-expression-1 } … [ UPON { data-name-2 } … ] } …
      *>     [ RESET ON { data-name-3 | FINAL } ] [ rounded-phrase ]
      *> and 13.18.54.3 SR1 confirms it: "Each data-name-1, identifier-1 or arithmetic-expression-1 is an addend."
      *> The grammar had `sumOperand : dataReference (OF reportName)?` — no expression form at all — so `SUM WS-K + 1`
      *> died as a raw parse error at every edition.  SR6 governs what such an expression may contain: "If the
      *> addend is arithmetic-expression-1, any identifiers it contains may reference entries in any section of the
      *> data division other than the report section."  13.18.54.4 GR3 gives it its accumulation: "The adding is
      *> consistent with the general rules of the ADD statement with the ON SIZE ERROR phrase or, in the case of an
      *> arithmetic expression, the COMPUTE statement with the ON SIZE ERROR phrase."
      *>
      *> ⚠ DETERMINATION — WHAT THE SUM CLAUSE'S ROUNDED PHRASE ROUNDS.  13.18.54.4 GR4 says "the content of the
      *> sum counter is computed according to the general rules for the COMPUTE statement with the ROUNDED
      *> phrase".  WiseOwl COBOL reads that as governing the ACCUMULATION of each addend into the counter (GR3's
      *> implicit ADD/COMPUTE).  The rejected reading is that it governs GR4's subsequent MOVE of the counter to
      *> the printable item: GR1 derives the counter's digits, integral AND fractional, from that item's own
      *> PICTURE, so that transfer is always scale-identical and the phrase could never change any result — a
      *> reading that makes a normative phrase dead.  13.18.54.3 SR3 ("The ROUNDED phrase may be specified in the
      *> SUM clause only if the COLUMN clause is specified for the subject of the entry") is honoured either way.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  WS-K = 10, WS-F = 1.55, WS-M = 3.  One GENERATE, so GR7 c) 1)
      *> accumulates each addend exactly once into a counter GR2 zeroed at the INITIATE.
      *>   COLUMN 1  PIC 9999 SUM WS-K + 1            — the expression addend: 10 + 1            => 0011
      *>   COLUMN 7  PIC 9999 SUM WS-K * WS-M WS-K    — GR9: "If the SUM clause specifies more than
      *>                                                one addend, the result is the same as when all
      *>                                                the addends were summed separately … and the
      *>                                                results added together": 30 + 10             => 0040
      *>   COLUMN 13 PIC 9999 SUM WS-F ROUNDED        — counter scale 0 (GR1 from PIC 9999); 1.55
      *>                                                rounded away from zero (14.7.4.3 rule 1 — no
      *>                                                DEFAULT ROUNDED MODE clause, so
      *>                                                NEAREST-AWAY-FROM-ZERO)                   => 0002
      *>   COLUMN 19 PIC 9999 SUM WS-F                — the same addend truncated (14.7.4.3 r2)   => 0001
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB883RSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb883rse.txt".
           SELECT CHK ASSIGN TO "pb883rse.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-SE.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-K    PIC 99    VALUE 10.
       01  WS-M    PIC 99    VALUE 3.
       01  WS-F    PIC 9V99  VALUE 1.55.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-SE CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9999 SUM WS-K + 1.
               03  COLUMN 7  PIC 9999 SUM WS-K * WS-M WS-K.
               03  COLUMN 13 PIC 9999 SUM WS-F ROUNDED.
               03  COLUMN 19 PIC 9999 SUM WS-F.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-SE.
           GENERATE DET.
           TERMINATE R-SE.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           GOBACK.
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
       END PROGRAM PB883RSE.
      *>--- test
      *> id: pb5022_report_sum_crossfoot_same_group
      *> rules: [SR-13.18.54.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5022 - the LEGAL side of the COBOL-85 crossfoot: 1985:XIII.3.19.3 SR1 admits, in a SUM clause written without UPON, a
      *> sum counter "defined ... in the same report group that contains this SUM clause", and 1985:XIII.3.19.4 GR9 a) names the
      *> accumulation of such an addend "crossfooting". COBOL-2002 and later refuse it (2002:13.16.52.2 SR3 b), 2023:13.18.54.3 SR4 b)):
      *> conformance:negative/pb5022-sum-crossfoot-same-group is the refused side.
      *> DERIVATION. Two details each add WS-A (2) and WS-B (3) into the sum counters SA and SB (XIII.3.19.4 GR2), so at the report's
      *> end SA = 4 and SB = 6, and the control footing crossfoots TOT = SA + SB = 10: the footing line is 04, 06 and 010 in columns
      *> 1, 5 and 9. The details print on lines 1 and 2 (the SOURCE item WS-A, 2), the footing on line 3 (LINE PLUS 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5022P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5022P.TXT".
           SELECT CHK ASSIGN TO "PB5022P.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A PIC 9 VALUE 2.
       01  WS-B PIC 9 VALUE 3.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL PAGE LIMIT IS 10 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-A.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  SA COLUMN 1 PIC 99 SUM WS-A.
           05  SB COLUMN 5 PIC 99 SUM WS-B.
           05  TOT COLUMN 9 PIC 999 SUM SA SB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:11) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB5022P.
      *>--- test
      *> id: pb5046_report_sum_in_detail
      *> rules: [SR-13.18.54.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5046 - the LEGAL side of a SUM entry outside a control footing. 1985:XIII.3.19.3 SR3 admits a SUM clause only in a
      *> control footing; COBOL-2002 and later name a detail as a SUM group too (2023:13.18.54.3 SR4 f)).
      *> conformance:negative/pb5046-sum-not-in-control-footing is the refused side at COBOL-85.
      *> DERIVATION. T is a SUM entry of a detail with no UPON: 2023:13.18.54.4 GR7 c) 1. adds the addend WS-A (2) whenever a GENERATE
      *> is executed for the report, GR4 moves the counter to the printable item, and GR2 resets it at the end of the processing of the
      *> report group in which it prints. Each of the two details therefore prints WS-A (2) in column 1 and the counter 02 in column 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5046P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5046P.TXT".
           SELECT CHK ASSIGN TO "PB5046P.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE WS-A.
           05  T COLUMN 5 PIC 99 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:11) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB5046P.
      *>--- test
      *> id: pb5047_report_sum_names_source_entry
      *> rules: [SR-13.18.54.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5047 - the LEGAL side of a SUM data-name-1 naming a SOURCE entry. 1985:XIII.3.19.3 SR1 requires an identifier of the
      *> Report Section to reference a sum counter; 2023:13.18.54.4 GR6 adds, for an entry with a SOURCE clause, the operand of that clause.
      *> conformance:negative/pb5047-sum-addend-source-entry is the refused side at COBOL-85.
      *> DERIVATION. DA is a SOURCE entry of the detail; TOT, in the control footing, adds DA's operand WS-A (2) when the detail is
      *> processed (GR7 a)), once per GENERATE. The two details print 2 on lines 1 and 2, and the footing prints TOT = 04 on line 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5047P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5047P.TXT".
           SELECT CHK ASSIGN TO "PB5047P.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL PAGE LIMIT IS 10 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  DA COLUMN 1 PIC 9 SOURCE WS-A.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT COLUMN 1 PIC 99 SUM DA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = SYM-X0A
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = SYM-X0C
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = SYM-X0D
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:11) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB5047P.
