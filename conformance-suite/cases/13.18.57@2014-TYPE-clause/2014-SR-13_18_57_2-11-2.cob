      *>--- conformance-case
      *> id: 2014-SR-13_18_57_2-11-2
      *> rules: [2014-SR-13.18.57.2-11, 2002-SR-13.16.55.2-11,
      *>    SR-13.18.57.3-11]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR11 (§2014:13.18.57.2 SR11,
      *> §2002:13.16.55.2 SR11): "Following CONTROL HEADING or CONTROL
      *> FOOTING, data-name-1, data-name-2, or FINAL may be omitted only
      *> if the CONTROL clause in the corresponding report description
      *> entry contains exactly one operand." The one operand is FINAL,
      *> and both groups leave it out. The heading is printed before the
      *> first detail and the footing at the end. Fails if a group
      *> without an operand is given a data-name as its control only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2014SR131857211BFINAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D2014SR131857211BFINAL.TXT".
           SELECT CHK ASSIGN TO "D2014SR131857211BFINAL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I PIC 99 VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-KEY PIC XX VALUE "AA".
       01  WS-N PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  H1 TYPE CH LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "H1".
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DE1".
       01  F1 TYPE CF LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "F1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DE1.
           GENERATE DE1.
           TERMINATE R.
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
           STOP RUN.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:6) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
