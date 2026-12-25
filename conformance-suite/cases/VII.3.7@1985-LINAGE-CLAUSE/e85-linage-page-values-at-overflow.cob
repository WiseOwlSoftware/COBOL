      *>--- conformance-case
      *> id: e85-linage-page-values-at-overflow
      *> rules: [1985-GR-VII.3.7.4-7]
      *> accept: [85]
      *> requires: [A.3-37, A.3-37-line]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR7: the values of data-name-1, data-name-3
      *> and data-name-4 at the time of OPEN OUTPUT are those of the
      *> first logical page, and their values at the time "a page
      *> overflow condition occurs are used to specify the number of
      *> lines that are to comprise each of the indicated sections for
      *> the next logical page". Page 1: top 1, body 2, bottom 0, 3
      *> lines; AAAA stands on body line 2, line 3. The items become 3,
      *> 4 and 2 before the overflow: page 2 begins on line 4, its body
      *> on line 7, BBBB; it has 9 lines, 4 to 12. The items become 0,
      *> 2 and 0: page 3 begins on line 13 with its body, CCCC. The
      *> file is read back character by character and its line ends
      *> counted. A compiler that keeps the first values puts B on line
      *> 5, one that uses the new bottom margin for the page that ends
      *> puts it on line 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF ARE 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85A08.PRT".
           SELECT R ASSIGN TO "E85A08.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS LN-B LINES
               LINES AT TOP LN-T
               LINES AT BOTTOM LN-M.
       01  P-R PIC X(4).
       FD  R.
       01  R-C PIC X.
       WORKING-STORAGE SECTION.
       01  LN-B PIC 9 VALUE 2.
       01  LN-T PIC 9 VALUE 1.
       01  LN-M PIC 9 VALUE 0.
       01  EOF-SW PIC X VALUE "N".
       01  POSN PIC 99 VALUE 1.
       01  LAST-C PIC X VALUE SPACE.
       01  LN-X PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT P.
           MOVE "AAAA" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE 4 TO LN-B.
           MOVE 3 TO LN-T.
           MOVE 2 TO LN-M.
           MOVE "BBBB" TO P-R.
           WRITE P-R AFTER ADVANCING 1 LINE.
           MOVE 2 TO LN-B.
           MOVE 0 TO LN-T.
           MOVE 0 TO LN-M.
           MOVE "CCCC" TO P-R.
           WRITE P-R AFTER ADVANCING 4 LINES.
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
           IF (R-C = "A" OR "B" OR "C") AND R-C NOT = LAST-C
               MOVE R-C TO LAST-C
               MOVE POSN TO LN-X
               DISPLAY R-C " ON LINE " LN-X.
