      *>--- conformance-case
      *> id: 2014-GR-13_18_54_3-6
      *> rules: [2014-GR-13.18.54.3-6, GR-13.18.54.4-6,
      *>    2002-GR-13.16.52.3-6]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR6 (§2014:13.18.54.3 GR6, §2002:13.16.52.3
      *> GR6): the additions necessary to compute the value of a sum
      *> counter that is an addend "are completed before the adding of
      *> the operand into the current sum counter." X1 sums Y1, and Y1
      *> sums Z1; each is declared before the counter it adds. K is 3
      *> and there are two details, so each of the four Z1 is 6, each
      *> of the two Y1 the total of two of them, 12, and X1 is 24.
      *> Fails if the counters are added in the order of their entries:
      *> X1 and Y1 would be 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "E2.TXT".
           SELECT CHK ASSIGN TO "E2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01 K PIC 9 VALUE 3.

       REPORT SECTION.
       RD  R CONTROL FINAL.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL.
           02  LINE PLUS 1.
             03  X1 COLUMN 1 PIC ZZ9 SUM Y1.
           02  LINE PLUS 1.
             03  Y1 COLUMN 1 5 PIC ZZ9 SUM Z1.
           02  LINE PLUS 1 OCCURS 2.
             03  Z1 COLUMN 1 5 PIC ZZ9 SUM K.
       PROCEDURE DIVISION.

       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DL.
           GENERATE DL.
           TERMINATE R.
           CLOSE PRT.
           PERFORM SHOW-FILE.
           STOP RUN.
       SHOW-FILE.
           OPEN INPUT CHK.
           MOVE "N" TO WS-EOF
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
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:30) "]"
           END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
