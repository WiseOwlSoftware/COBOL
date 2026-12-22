      *>--- conformance-case
      *> id: pb7875-control-binary-reference-modified
      *> rules: [SR-13.18.16.3-4, SR-8.4.3.3.3-1,
      *>     2002-SR-13.16.15.2-4, 2002-SR-8.4.2.3.2-1,
      *>     2014-SR-13.18.16.2-4, 2014-SR-8.4.2.3.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7875. A CONTROL operand may be reference-modified
      *> (§2023:13.18.16.3 SR4), under the rules of reference
      *> modification: identifier-1 is of usage display or national
      *> (§2023:8.4.3.3.3 SR1, §2002:8.4.2.3.2 SR1, §2014:8.4.2.3.2
      *> SR1). A COMPUTATIONAL item is neither: REFUSED. The accepted
      *> usages are in pb7875_control_numeric_reference_modified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7875B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7875b.txt".
           SELECT CHK ASSIGN TO "pb7875b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  G PIC 99 COMP.
       REPORT SECTION.
       RD  R1 CONTROL IS G(1:1).
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF G(1:1) LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DL.
           TERMINATE R1.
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
