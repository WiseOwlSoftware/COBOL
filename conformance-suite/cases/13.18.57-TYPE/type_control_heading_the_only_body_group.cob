      *>--- conformance-case
      *> id: type_control_heading_the_only_body_group
      *> rules: [2002-SR-13.16.55.2-15, 2014-SR-13.18.57.2-15,
      *>    SR-13.18.57.3-15, 2002-SR-13.16.55.2-16,
      *>    2014-SR-13.18.57.2-16, SR-13.18.57.3-16,
      *>    1985-SR-XIII.3.20.3-7]
      *> accept: {from: 85}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR15 (§2014:13.18.57.2 SR15,
      *> §2002:13.16.55.2 SR15): "Groups of type DETAIL, CONTROL
      *> HEADING, and CONTROL FOOTING are referred to as body groups.
      *> Each report description shall include at least one body group."
      *> The one group of this report is a CONTROL HEADING, and SR16
      *> asks for no DETAIL, as the program has GENERATE report-name
      *> statements alone. The heading is printed at the first GENERATE
      *> and at the control break. Fails if only a DETAIL or a CONTROL
      *> FOOTING counts as a body group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYCHONL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "TYCHONL.TXT".
           SELECT CHK ASSIGN TO "TYCHONL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  CX      PIC X     VALUE "A".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R1 CONTROL IS CX.
       01  TYPE CH CX LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "CH".
           03  COLUMN 4 PIC X SOURCE CX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE R1.
           GENERATE R1.
           MOVE "B" TO CX.
           GENERATE R1.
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
           IF CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
               PERFORM SHOW-LINE
           ELSE
               ADD 1 TO WS-I
               IF WS-I NOT > 8
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
