      *>--- conformance-case
      *> id: linage-values-at-each-open-85
      *> rules: [1985-GR-VII.3.7.4-7, 1985-GR-VII.3.7.4-8]
      *> accept: [85]
      *> requires: [A.3-37, A.3-37-line]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR7 a: the values of data-name-1, data-name-3
      *> and data-name-4 "at the time an OPEN statement with the OUTPUT
      *> phrase is executed for the file, are used to specify the number
      *> of lines that are to comprise each of the indicated sections
      *> for the first logical page". GR8 says the same of data-name-2
      *> and "the footing area for the first logical page". The items
      *> are changed before each OPEN, also before the first.
      *> File P, page 1 at the first OPEN: top 2, body 3, bottom 1, 6
      *> lines. LINAGE-COUNTER is 1 after the OPEN, so A stands on body
      *> line 2, line 4; B, 2 lines on, passes the body and stands on
      *> body line 1 of page 2, line 6 + 3 = 9. At the second OPEN: top
      *> 0, body 2, bottom 0. A is on line 2 and B on line 3. The VALUE
      *> clauses (top 1, body 2, bottom 0) put A on line 3 both times,
      *> the values of the last page put A on line 4 again. The file is
      *> read back character by character and its line ends counted.
      *> File F has a body of 6 lines. Its footing area begins at line 4
      *> at the first OPEN: the writes reach lines 2, 3 and 4, and the
      *> third gives the end-of-page condition. At the second OPEN it
      *> begins at line 3, which the second write reaches. The VALUE
      *> clause, 2, gives the condition at the first write.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNATOP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "LNATOP.PRT".
           SELECT R ASSIGN TO "LNATOP.PRT".
           SELECT F ASSIGN TO "LNATOPF.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS LN-B LINES
               LINES AT TOP LN-T
               LINES AT BOTTOM LN-M.
       01  P-R PIC X(4).
       FD  R.
       01  R-C PIC X.
       FD  F
           LINAGE IS 6 LINES WITH FOOTING AT LN-F.
       01  F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  LN-B PIC 9 VALUE 2.
       01  LN-T PIC 9 VALUE 1.
       01  LN-M PIC 9 VALUE 0.
       01  LN-F PIC 9 VALUE 2.
       01  EOF-SW PIC X.
       01  POSN PIC 99.
       01  LAST-C PIC X.
       01  LN-X PIC XX.
       PROCEDURE DIVISION.
       P1.
           MOVE 3 TO LN-B.
           MOVE 2 TO LN-T.
           MOVE 1 TO LN-M.
           PERFORM P2.
           DISPLAY "SECOND OPEN".
           MOVE 2 TO LN-B.
           MOVE 0 TO LN-T.
           MOVE 0 TO LN-M.
           PERFORM P2.
           MOVE 4 TO LN-F.
           OPEN OUTPUT F.
           PERFORM P5 3 TIMES.
           CLOSE F.
           DISPLAY "SECOND OPEN".
           MOVE 3 TO LN-F.
           OPEN OUTPUT F.
           PERFORM P5 2 TIMES.
           CLOSE F.
           STOP RUN.
       P2.
           OPEN OUTPUT P.
           MOVE "AAAA" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE "BBBB" TO P-R.
           WRITE P-R AFTER ADVANCING 2 LINES.
           CLOSE P.
           MOVE "N" TO EOF-SW.
           MOVE 1 TO POSN.
           MOVE SPACE TO LAST-C.
           OPEN INPUT R.
           PERFORM P3 UNTIL EOF-SW = "Y".
           CLOSE R.
       P3.
           READ R AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N"
               IF R-C = SYM-LF
                   ADD 1 TO POSN
               ELSE
                   PERFORM P4.
       P4.
           IF (R-C = "A" OR "B") AND R-C NOT = LAST-C
               MOVE R-C TO LAST-C
               MOVE POSN TO LN-X
               DISPLAY R-C " ON LINE " LN-X.
       P5.
           MOVE "FFFF" TO F-R.
           WRITE F-R AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "EOP"
               NOT AT END-OF-PAGE DISPLAY "NOT EOP"
           END-WRITE.
