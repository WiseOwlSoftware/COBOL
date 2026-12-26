      *>--- conformance-case
      *> id: source-sum-counter-of-another-group-85
      *> rules: [1985-SR-XIII.3.18.3-1]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.18.3 SR1c: identifier-1 may be a "Sum counter that
      *> is part of the report within which the SOURCE clause appears."
      *> TOT-F is defined in the control footing of FINAL, and the SOURCE
      *> clause that names it stands in the control footing of WS-K,
      *> another report group of the same report.
      *> Derivation (§1985:XIII.4.3.4 GR6): the third GENERATE statement
      *> senses the break at WS-K and presents its footing before the
      *> detail's amount is added, so TOT-F is 10 + 20 = 030. TERMINATE
      *> presents all footings, the minor one first (§1985:XIII.4.7.4
      *> GR1): 030 + 5 = 035 in both.
      *> Fails if a sum counter is accepted as the source only within the
      *> report group that defines it, or if another value is moved.
      *> The report file is read back a character at a time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7SRCSUM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "p7srcsum.txt".
           SELECT CHK ASSIGN TO "p7srcsum.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC X     VALUE "A".
       01  WS-A    PIC 9(3)  VALUE 10.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE FINAL WS-K.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
           02  COLUMN 3 PIC 9(3) SOURCE IS WS-A.
       01  CF-K TYPE CF WS-K LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "K".
           02  COLUMN 3 PIC 9(3) SOURCE IS TOT-F.
       01  CF-F TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
           02  TOT-F COLUMN 3 PIC 9(3) SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           MOVE 20 TO WS-A.
           GENERATE DE-1.
           MOVE "B" TO WS-K.
           MOVE 5 TO WS-A.
           GENERATE DE-1.
           TERMINATE R-1.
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
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-CR
                   MOVE 0 TO WS-I
               ELSE
                   ADD 1 TO WS-I
                   IF CHK-REC NOT = SPACE
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:6) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
