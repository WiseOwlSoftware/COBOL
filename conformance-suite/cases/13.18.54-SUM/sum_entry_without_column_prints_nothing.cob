      *>--- conformance-case
      *> id: sum_entry_without_column_prints_nothing
      *> rules: [GR-13.18.54.4-4, 2014-GR-13.18.54.3-4]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR4 (§2014:13.18.54.3 GR4) moves the sum
      *> counter to the printable item of the entry. An entry without a
      *> COLUMN clause has none (§2023:13.18.54.4 GR5: "the associated
      *> printable item, if any"), so the entry T of the control
      *> footing prints nothing: its line has the F alone. T has its
      *> counter all the same, 6 + 6. Fails if the counter is printed
      *> for an entry without a COLUMN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10SUMNC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M10SUMNC.TXT".
           SELECT CHK ASSIGN TO "M10SUMNC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 6.
       01  T-E PIC Z9.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I PIC 999 VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  D TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  T PIC 99 SUM W.
           03  COLUMN 5 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R
           GENERATE D
           GENERATE D
           MOVE T TO T-E
           DISPLAY "COUNTER " T-E
           TERMINATE R
           CLOSE PRT
           PERFORM SHOW-FILE
           STOP RUN.
       SHOW-FILE.
           OPEN INPUT CHK
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
               PERFORM SHOW-LINE
           ELSE
               ADD 1 TO WS-I
               IF WS-I NOT > 8
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES DISPLAY "[" WS-LINE "]" END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
