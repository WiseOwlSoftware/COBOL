      *>--- conformance-case
      *> id: 2014-SR-13_18_54_2-9
      *> rules: [SR-13.18.54.3-9, 2014-SR-13.18.54.2-9]
      *> accept: {from: 2014}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.54.2 SR9 (SUM clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft for 2014-SR-13.18.54.2-9: SUM is the clause when FUNCTION ALL INTRINSIC includes it implicitly
      *> §2023:13.18.54.3 SR9 keeps the rule. Fails if SUM (K * M) or
      *> SUM K M is taken as the function: 60 and 22 are sums over two
      *> details, 11 is the function's value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S9.TXT".
           SELECT CHK ASSIGN TO "S9.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01 K PIC 9 VALUE 5.
       01 M PIC 9 VALUE 6.

       REPORT SECTION.
       RD  R CONTROL FINAL.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC ZZ9 SUM (K * M).
           02  COLUMN 5 PIC ZZ9 SUM K M.
           02  COLUMN 9 PIC ZZ9 SOURCE FUNCTION SUM(K M).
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
