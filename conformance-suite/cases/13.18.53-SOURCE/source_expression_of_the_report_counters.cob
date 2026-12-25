      *>--- conformance-case
      *> id: source_expression_of_the_report_counters
      *> rules: [SR-13.18.53.3-4, 2014-SR-13.18.53.2-4,
      *>    2002-SR-13.16.51.2-4]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.3 SR4 (§2014:13.18.53.2 SR4, §2002:13.16.51.2
      *> SR4): "If identifier-1 specifies a report section item, it
      *> shall be a report counter identifier or a sum counter defined
      *> in the current report. This same Syntax rule applies to any
      *> identifier appearing in arithmetic-expression-1."
      *> LINE-COUNTER, PAGE-COUNTER and the sum counter SC stand each
      *> in an arithmetic expression. The program reads the print file
      *> back and shows each line that is not blank, without the
      *> characters that end a line or a page.
      *> The two details stand on the lines 1 and 2 of page 1:
      *> LINE-COUNTER + 1 is 02 and 03, PAGE-COUNTER + 4 is 05. The sum
      *> counter holds 1 and, because it is reset after it was printed,
      *> then 7: SC + 1 is 02 and 08.
      *> Fails if a compiler refuses a report section item in an
      *> expression, or evaluates it before the counter has its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCCNTR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SRCCNTR.TXT".
           SELECT CHK ASSIGN TO "SRCCNTR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-A    PIC 9 VALUE 1.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(16) VALUE SPACES.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DT TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 99 SOURCE LINE-COUNTER + 1.
           03  COLUMN 4 PIC 99 SOURCE PAGE-COUNTER + 4.
           03  SC COLUMN 7 PIC 99 SUM W-A.
           03  COLUMN 10 PIC 99 SOURCE SC + 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DT.
           MOVE 7 TO W-A.
           GENERATE DT.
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
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 16
                       MOVE CHK-REC TO WS-LINE (WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
