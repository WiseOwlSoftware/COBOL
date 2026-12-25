      *>--- conformance-case
      *> id: suite23_report_value_literals
      *> rules: [SR-13.18.63.3-34, GR-13.18.63.4-21, GR-13.18.63.4-22, SR-13.18.63.3-8, GR-13.18.63.4-7]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR34 gives a report item SR11 (a numeric
      *> literal is edited, one of an alphanumeric-edited item is not)
      *> and SR17 (VALUE and VALUES are equivalent). §2023:
      *> 13.18.63.4 GR21 gives it GR7 (aligned to the left, whatever
      *> JUSTIFIED says), GR8 (a zero written as text is not blanked,
      *> a numeric one is) and GR9 (every occurrence). GR22: the
      *> literal is printed whenever the item is, which GROUP
      *> INDICATE, PRESENT WHEN and OCCURS DEPENDING may prevent.
      *> Line 1 of a GENERATE: "  7", "a-b", "AB   ", "00.0", four
      *> spaces, "zz". Line 2: G on the first
      *> GENERATE only, P while W-P is Y, W-N times o. The second
      *> GENERATE has W-P N and W-N 3.
      *> Fails if a literal is edited, moved or blanked otherwise, or
      *> an item is printed or left out against its clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VREP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S23VREP.TXT".
           SELECT CHK ASSIGN TO "S23VREP.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-P     PIC X     VALUE "Y".
       01  W-N     PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(26) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMIT 60 LINES.
       01  D TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC ZZ9 VALUE 7.
               05  COLUMN 5 PIC XBX VALUES "a-b".
               05  COLUMN 9 PIC X(5) JUSTIFIED RIGHT VALUE "AB".
               05  COLUMN 15 PIC 99.9 BLANK WHEN ZERO VALUE "00.0".
               05  COLUMN 20 PIC 99.9 BLANK WHEN ZERO VALUE 0.
               05  COLUMN 25 PIC X OCCURS 2 TIMES STEP 1 VALUE "z".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "G" GROUP INDICATE.
               05  COLUMN 3 PIC X VALUE "P" PRESENT WHEN W-P = "Y".
               05  COLUMN 5 PIC X VALUE "o"
                   OCCURS 1 TO 3 TIMES DEPENDING ON W-N STEP 2.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D.
           MOVE "N" TO W-P.
           MOVE 3 TO W-N.
           GENERATE D.
           TERMINATE R.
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
           EVALUATE TRUE
               WHEN CHK-REC = SYM-LF OR SYM-FF OR SYM-CR
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 26
                       MOVE CHK-REC TO WS-LINE (WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY WS-LINE
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
