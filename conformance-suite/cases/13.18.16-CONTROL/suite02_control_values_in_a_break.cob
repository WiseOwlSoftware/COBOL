      *>--- conformance-case
      *> id: suite02_control_values_in_a_break
      *> rules: [GR-13.18.16.4-4, 2014-GR-13.18.16.3-4,
      *>    2002-GR-13.16.15.3-4, GR-13.18.16.4-5,
      *>    2014-GR-13.18.16.3-5, 2002-GR-13.16.15.3-5]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.4 GR4 (§2014:13.18.16.3 GR4,
      *> §2002:13.16.15.3 GR4): in a control break the prior values
      *> are in the control data items while a control footing is
      *> printed, "any reference to a control data item in a
      *> control footing will always yield the value that the
      *> control data item had before the control break", and the
      *> new values are there again for what follows. R1 has a
      *> control footing with K as its source. R2 has none: "the
      *> new current values of the control data items are stored in
      *> the corresponding prior controls", so its second break is
      *> found as well, and its headings show the new values.
      *> TERMINATE prints the footing with the prior value too
      *> (GR5), B, although K holds C. A compiler that prints the
      *> current value in the footing prints F B and F C.
      *> GR5 puts the prior controls into the control data items "if
      *> any control footing is defined for the report": R2 has none,
      *> so K, which is R at its TERMINATE and was P at the last
      *> GENERATE, is R after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CVB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02CVBR".
           SELECT CHK ASSIGN TO "S02CVBR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-END PIC X.
       01  W-L PIC 99.
       01  W-I PIC 99.
       01  W-LINES.
           05  W-LINE PIC X(40) OCCURS 15.
       01  K PIC X.
       REPORT SECTION.
       RD  R1 CONTROL IS K.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
           03  COLUMN 3 PIC X SOURCE K.
       01  TYPE CONTROL FOOTING K LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "F".
           03  COLUMN 3 PIC X SOURCE K.
       RD  R2 CONTROL IS K.
       01  TYPE CONTROL HEADING K LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "H".
           03  COLUMN 3 PIC X SOURCE K.
       01  D2 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "E".
           03  COLUMN 3 PIC X SOURCE K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           MOVE "A" TO K
           GENERATE D1
           MOVE "B" TO K
           GENERATE D1
           MOVE "C" TO K
           TERMINATE R1
           INITIATE R2
           MOVE "P" TO K
           GENERATE D2
           MOVE "Q" TO K
           GENERATE D2
           GENERATE D2
           MOVE "P" TO K
           GENERATE D2
           MOVE "R" TO K
           TERMINATE R2
           DISPLAY "AFTER " K
           CLOSE PRT
           MOVE "N" TO W-END
           MOVE 1 TO W-L
           MOVE 0 TO W-I
           MOVE SPACES TO W-LINES
           OPEN INPUT CHK
           PERFORM UNTIL W-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-END
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM VARYING W-L FROM 1 BY 1 UNTIL W-L > 15
               IF W-LINE (W-L) NOT = SPACES
                   DISPLAY "[" W-LINE (W-L) (1:3) "]"
               END-IF
           END-PERFORM
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               IF W-I > 0
                   ADD 1 TO W-L
                   MOVE 0 TO W-I
               END-IF
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO W-I
                   MOVE CHK-REC TO W-LINE (W-L) (W-I:1)
               END-IF
           END-IF.
