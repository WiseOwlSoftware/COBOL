      *>--- conformance-case
      *> id: report_occurs_intervals
      *> rules: [GR-13.18.38.4-10, SR-13.18.38.3-25,
      *>    2014-SR-13.18.38.2-25, 2002-SR-13.16.36.2-21,
      *>    2002-SR-13.16.36.2-22, 2002-SR-13.16.36.2-23,
      *>    2002-SR-13.16.36.2-24, 2002-GR-13.16.36.3-10,
      *>    2002-GR-13.16.36.3-11, 2002-GR-13.16.36.3-12,
      *>    2002-GR-13.13.3-3, GR-13.15.4-3, 2002-FMT-13.16.36.1,
      *>    2002-GR-13.16.61.3-18, FMT-13.18.38.2, GR-13.18.38.4-12,
      *>    2014-GR-13.18.38.3-12, SR-13.18.38.3-24, 2002-SR-13.13.2-9,
      *>    2014-SR-13.15.2-9, SR-13.15.3-9, 2014-GR-13.15.3-3,
      *>    2014-SR-13.18.38.2-24, 2014-GR-13.18.38.3-10,
      *>    SR-13.18.38.3-27, 2014-SR-13.18.38.2-27]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.3 GR10, GR11, GR12: the repetitions of a
      *> report group entry. The program reads the print file back
      *> and shows each line that is not blank; the characters that
      *> end a line or a page are dropped. Columns 30-31 show LINE-
      *> COUNTER, the line number while the line is printed
      *> (§2002:8.4.2.14.3 GR4); the first line is 1.
      *> No optional phrase (GR10). a) x with COLUMN PLUS 2 three
      *> times: 2, 4, 6. b) the group A PLUS 1, B PLUS 2 twice: 1,
      *> 3, 4, 6. c) LINE PLUS 2 twice: C on lines 4 and 6. d) the
      *> group of LINE PLUS 1 and LINE PLUS 2 twice: D 7, E 9, D
      *> 10, E 12.
      *> GR11: PIC ZZ9 edits each of the three repetitions.
      *> STEP (GR12). a) COLUMN 2 STEP 4: 2, 6, 10. b) the group F
      *> at 1, G at 3 STEP 6: 1, 3, 7, 9. c) LINE PLUS 1 STEP 2: H
      *> on 15 and 17. d) the group of two lines STEP 3: I 18, J
      *> 19, I 21, J 22.
      *> DEPENDING ON W-N, the last entry of the group: the first
      *> GENERATE has W-N 2, the second 3: that many K, two columns
      *> apart. D3 leaves the optional words TIMES and ON out: with
      *> W-N 2 it prints two L.
      *> Fails if a repetition is printed in place of the one
      *> before it, if the interval of a group is that of its last
      *> item, or if W-N is not read.
      *> §2023:13.18.38.4 GR10 keeps the rule, a) to d). Fails if a
      *> repetition is not placed as an entry of its own with the same
      *> relative clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTOCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "RPTOCC.TXT".
           SELECT CHK ASSIGN TO "RPTOCC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-N     PIC 9     VALUE 2.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(32) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMIT IS 60 LINES.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN PLUS 2 PIC X VALUE "x" OCCURS 3.
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  LINE PLUS 1.
               05  OCCURS 2 TIMES.
                   07  COLUMN PLUS 1 PIC X VALUE "A".
                   07  COLUMN PLUS 2 PIC X VALUE "B".
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  LINE PLUS 2 OCCURS 2 TIMES.
               05  COLUMN 1 PIC X VALUE "C".
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  OCCURS 2 TIMES.
               05  LINE PLUS 1.
                   07  COLUMN 1 PIC X VALUE "D".
                   07  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
               05  LINE PLUS 2.
                   07  COLUMN 1 PIC X VALUE "E".
                   07  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  LINE PLUS 1.
               05  COLUMN 2 PIC ZZ9 SOURCE W-N OCCURS 3 STEP 4.
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  LINE PLUS 1.
               05  OCCURS 2 TIMES STEP 6.
                   07  COLUMN 1 PIC X VALUE "F".
                   07  COLUMN 3 PIC X VALUE "G".
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  LINE PLUS 1 OCCURS 2 TIMES STEP 2.
               05  COLUMN 1 PIC X VALUE "H".
               05  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
           03  OCCURS 2 TIMES STEP 3.
               05  LINE PLUS 1.
                   07  COLUMN 1 PIC X VALUE "I".
                   07  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
               05  LINE PLUS 1.
                   07  COLUMN 1 PIC X VALUE "J".
                   07  COLUMN 30 PIC 99 SOURCE LINE-COUNTER.
       01  D2 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "K"
                   OCCURS 1 TO 3 TIMES DEPENDING ON W-N STEP 2.
       01  D3 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "L"
                   OCCURS 1 TO 3 DEPENDING W-N STEP 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
       GENERATE D1.
       GENERATE D2.
       MOVE 3 TO W-N.
       GENERATE D2.
       MOVE 2 TO W-N.
       GENERATE D3.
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
