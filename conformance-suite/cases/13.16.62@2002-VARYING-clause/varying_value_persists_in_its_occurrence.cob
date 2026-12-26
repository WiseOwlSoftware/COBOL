      *>--- conformance-case
      *> id: varying_value_persists_in_its_occurrence
      *> rules: [SR-13.18.64.3-3, GR-13.18.63.4-23,
      *>    2002-GR-13.16.62.3-4, 2002-GR-13.16.61.3-19,
      *>    GR-13.18.64.4-3, 2002-GR-13.16.62.3-3, 2014-GR-13.18.64.3-3,
      *>    2002-SR-13.16.62.2-3, 2014-SR-13.18.64.2-3,
      *>    2002-FMT-13.16.61.1, 2014-FMT-13.18.63.1, FMT-13.18.63.2,
      *>    2002-SR-13.16.62.2-2, 2014-SR-13.18.64.2-2, SR-13.18.64.3-2,
      *>    GR-13.18.64.4-4, GR-13.18.64.4-1, 2014-GR-13.18.64.3-1,
      *>    2002-GR-13.16.62.3-1, 2002-SR-13.16.62.2-1,
      *>    2014-SR-13.18.64.2-1, SR-13.18.64.3-1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.62.3 GR4: "Each value of data-name-1,
      *> established in this way, persists throughout the
      *> processing of the associated occurrence". The program
      *> reads the print file back and shows each line that is not
      *> blank; the characters that end a line or a page are
      *> dropped.
      *> ROW is 1 on the first line and 2 on the second (GR3: no
      *> FROM and no BY). It is printed at column 1, subscripts W-L
      *> with COL at 3, 5 and 7, and gives V its FROM and its BY:
      *> 10, 11 on the first line, 20, 22 on the second. After all
      *> of them ROW is printed again at 20.
      *> The last two lines (§2002:13.16.61.3 GR19): six values go
      *> to three columns, then to the next line. The second column
      *> of each line is absent (PRESENT WHEN) and its value is
      *> assigned to it all the same: P and R, then S and U.
      *> Fails if an inner VARYING or a SOURCE changes ROW, or if
      *> the value of an absent item goes to the next item.
      *> §2023:13.18.64.3 SR3: ROW is referenced in the FROM and the BY
      *> phrase of a subordinate entry. §2023:13.18.63.4 GR23: the
      *> operands go to the items horizontally, then vertically, and
      *> those of suppressed items are used up: P and R, S and U. Fails
      *> if one of these differs.
      *> §2023:13.18.64.4 GR1: each entry establishes "an independent
      *> temporary integer data item". ROW keeps its value beside COL-NO
      *> and V, which vary below it. Fails if the entries of a report
      *> share one counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARPER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "VARPER.TXT".
           SELECT CHK ASSIGN TO "VARPER.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-TAB   VALUE "abcdef".
           03  W-ROW OCCURS 2.
               05  W-L PIC X OCCURS 3.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(32) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMIT IS 60 LINES.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1 OCCURS 2 TIMES VARYING ROW.
               05  COLUMN 1 PIC 9 SOURCE ROW.
               05  COLUMN 3 PIC X SOURCE W-L(ROW COL-NO)
                   OCCURS 3 TIMES STEP 2 VARYING COL-NO.
               05  COLUMN 10 PIC 99 SOURCE V
                   OCCURS 2 TIMES STEP 3
                   VARYING V FROM ROW * 10 BY ROW.
               05  COLUMN 20 PIC 9 SOURCE ROW.
           03  LINE PLUS 1 OCCURS 2 TIMES.
               05  COLUMN 1 PIC X VALUES "P" "Q" "R" "S" "T" "U"
                   OCCURS 3 TIMES STEP 3 VARYING I
                   PRESENT WHEN I NOT = 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
       GENERATE D1.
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
           PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 32
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
