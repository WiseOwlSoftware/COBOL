      *>--- conformance-case
      *> id: linage-integers-on-every-page-85
      *> rules: [1985-GR-VII.3.7.4-6]
      *> accept: [85]
      *> requires: [A.3-37, A.3-37-line]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR6: "Integer-1, integer-3, and integer-4, if
      *> specified, are used at the time the file is opened"; "These
      *> values are used for all logical pages written for that file
      *> during a given execution of the program."
      *> Top 1, body 2 and bottom 2 make a page of 5 lines, whose body
      *> is its lines 2 and 3 (GR1, GR10). LINAGE-COUNTER is 1 after the
      *> OPEN, so A stands on body line 2, line 3. B passes the body and
      *> stands on the first body line of page 2, line 5 + 2 = 7; C is
      *> on line 8. D is on the first body line of page 3, 10 + 2 = 12,
      *> and E on line 13. The file is read back character by character
      *> and its line ends counted. A compiler that sets no bottom
      *> margin after the first page puts D on line 10, one that sets no
      *> top margin after the second on line 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNEVPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "LNEVPG.PRT".
           SELECT R ASSIGN TO "LNEVPG.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 2 LINES
               LINES AT TOP 1
               LINES AT BOTTOM 2.
       01  P-R PIC X(4).
       FD  R.
       01  R-C PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       01  POSN PIC 99 VALUE 1.
       01  LAST-C PIC X VALUE SPACE.
       01  LN-X PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT P.
           MOVE "AAAA" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE "BBBB" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE "CCCC" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE "DDDD" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE "EEEE" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           CLOSE P.
           OPEN INPUT R.
           PERFORM P2 UNTIL EOF-SW = "Y".
           CLOSE R.
           STOP RUN.
       P2.
           READ R AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N"
               IF R-C = SYM-LF
                   ADD 1 TO POSN
               ELSE
                   PERFORM P3.
       P3.
           IF (R-C = "A" OR "B" OR "C" OR "D" OR "E")
                   AND R-C NOT = LAST-C
               MOVE R-C TO LAST-C
               MOVE POSN TO LN-X
               DISPLAY R-C " ON LINE " LN-X.
