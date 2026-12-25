      *>--- conformance-case
      *> id: 2014-GR-13_18_54_3-2
      *> rules: [2014-GR-13.18.54.3-2, 2014-GR-13.18.54.3-3,
      *>    GR-13.18.54.4-2, GR-13.18.54.4-3, 2002-GR-13.16.52.3-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR3 (§2014:13.18.54.3 GR3): the adding is
      *> consistent with "the ADD statement with the ON SIZE ERROR
      *> phrase or, in the case of an arithmetic expression, the COMPUTE
      *> statement with the ON SIZE ERROR phrase", and "Each addition is
      *> tested for size error". In the first control group K is 5 and Z
      *> is 0: S1, one digit, gets 5 + 5; S2 the quotient K / Z, a
      *> division by zero; S3, two digits, 625. All three have a size
      *> error, and "the printable item is filled with spaces" (GR4).
      *> S4 has 25 + 25, 50. GR2: "the sum counter is reset to zero and
      *> the size error indicator is unset at the end of the processing
      *> of the report group in which it is printed": with K and Z 1 the
      *> second footing prints 1 in each. Fails if the value of an
      *> expression is added without the test, if the program ends at
      *> the division, or if the indicator stays set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "C2.TXT".
           SELECT CHK ASSIGN TO "C2.TXT".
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
       01 Z PIC 9 VALUE 0.
       01 G PIC 9 VALUE 1.

       REPORT SECTION.
       RD  R CONTROLS ARE FINAL G.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF G LINE PLUS 1.
           02  S1 COLUMN 1 PIC 9 SUM K.
           02  S2 COLUMN 3 PIC 99 SUM (K / Z).
           02  S3 COLUMN 6 PIC 99 SUM (K * K * K * K).
           02  S4 COLUMN 9 PIC 99 SUM (K * K).
       PROCEDURE DIVISION.

       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DL.
           GENERATE DL.
           MOVE 2 TO G. MOVE 1 TO Z. MOVE 1 TO K.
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
