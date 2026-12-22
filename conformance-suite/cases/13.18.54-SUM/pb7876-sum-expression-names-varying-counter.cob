      *>--- conformance-case
      *> id: pb7876-sum-expression-names-varying-counter
      *> rules: [SR-13.18.54.3-6, 2002-SR-13.16.52.2-5,
      *>     2014-SR-13.18.54.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7876. §2023:13.18.54.3 SR6 (§2002:13.16.52.2 SR5,
      *> §2014:13.18.54.2 SR6): "If the addend is
      *> arithmetic-expression-1, any identifiers it contains may
      *> reference entries in any section of the data division other
      *> than the report section." U is defined by the VARYING clause
      *> of an entry of the report section (§2023:13.18.64.3 SR2):
      *> REFUSED by that rule, and not because U is not defined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7876A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb7876a.txt".
           SELECT CHK ASSIGN TO "pb7876a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  K PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 CONTROL FINAL.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC ZZ9 OCCURS 2 STEP 5 VARYING U
                 SUM (U * K).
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
