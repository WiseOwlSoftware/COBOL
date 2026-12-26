      *>--- conformance-case
      *> id: write-before-and-after-advancing-page-85
      *> rules: [1985-GR-VII.4.7.4-16, 1985-GR-VII.3.7.4-10]
      *> accept: [85]
      *> requires: [A.3-37, A.3-37-line, A.3-37-page]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.4 GR16 g and h: with PAGE the record is
      *> presented "before or after (depending on the phrase used) the
      *> device is repositioned to the next logical page" when the file
      *> has a LINAGE clause, and "to the next physical page" when it
      *> has none. What an advance leaves in the file is the
      *> implementor's; A.3-37-line and A.3-37-page in requires say
      *> that it is one line end for a line, and one form feed for a
      *> page in a file without a LINAGE clause. The program reads each
      *> file back one character at a time and shows what stands from
      *> the letter A to the letter D: the letters, / for a line feed
      *> and ^ for a form feed. P has no LINAGE clause. B is presented
      *> after the page is turned, C before it is turned again, and D
      *> follows: A^BC^D. PL has logical pages of 5 lines.
      *> LINAGE-COUNTER is 1 at the OPEN, so A is on line 2. B is on
      *> the first line of the next page, four line ends later; C is on
      *> the same line, and D on the first line of the third page, five
      *> later: A////BC/////D. Fails when PAGE is ignored, when BEFORE
      *> turns the page first (A^B^CD) and when AFTER presents the
      *> record first (AB^C^D).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGBFAF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF ARE 11 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "PGBFAF1.DAT" ORGANIZATION IS SEQUENTIAL.
           SELECT Q ASSIGN TO "PGBFAF1.DAT" ORGANIZATION IS SEQUENTIAL.
           SELECT PL ASSIGN TO "PGBFAF2.DAT" ORGANIZATION IS SEQUENTIAL.
           SELECT QL ASSIGN TO "PGBFAF2.DAT" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  P.
       01  P-REC PIC X.
       FD  Q.
       01  Q-REC PIC X.
       FD  PL LINAGE IS 5 LINES.
       01  PL-REC PIC X.
       FD  QL.
       01  QL-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X.
       01  B PIC X.
       01  WS-LINE PIC X(40).
       01  WS-PTR PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P
           MOVE "A" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
           MOVE "B" TO P-REC
           WRITE P-REC AFTER ADVANCING PAGE
           MOVE "C" TO P-REC
           WRITE P-REC BEFORE ADVANCING PAGE
           MOVE "D" TO P-REC
           WRITE P-REC BEFORE ADVANCING 0 LINES
           CLOSE P
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-PTR
           MOVE "N" TO WS-EOF
           OPEN INPUT Q
           PERFORM UNTIL WS-EOF = "Y"
               READ Q
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE Q-REC TO B
                       PERFORM SHOW
               END-READ
           END-PERFORM
           CLOSE Q
           DISPLAY "NO LINAGE=" WS-LINE
           OPEN OUTPUT PL
           MOVE "A" TO PL-REC
           WRITE PL-REC AFTER ADVANCING 1 LINE
           MOVE "B" TO PL-REC
           WRITE PL-REC AFTER ADVANCING PAGE
           MOVE "C" TO PL-REC
           WRITE PL-REC BEFORE ADVANCING PAGE
           MOVE "D" TO PL-REC
           WRITE PL-REC BEFORE ADVANCING 0 LINES
           CLOSE PL
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-PTR
           MOVE "N" TO WS-EOF
           OPEN INPUT QL
           PERFORM UNTIL WS-EOF = "Y"
               READ QL
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE QL-REC TO B
                       PERFORM SHOW
               END-READ
           END-PERFORM
           CLOSE QL
           DISPLAY "LINAGE=" WS-LINE
           STOP RUN.
       SHOW.
           IF B = "A"
               MOVE 1 TO WS-PTR
           END-IF
           IF WS-PTR > 0
               EVALUATE B
                   WHEN SYM-LF
                       MOVE "/" TO WS-LINE (WS-PTR:1)
                       ADD 1 TO WS-PTR
                   WHEN SYM-FF
                       MOVE "^" TO WS-LINE (WS-PTR:1)
                       ADD 1 TO WS-PTR
                   WHEN "A"
                   WHEN "B"
                   WHEN "C"
                   WHEN "D"
                       MOVE B TO WS-LINE (WS-PTR:1)
                       ADD 1 TO WS-PTR
               END-EVALUATE
           END-IF
           IF B = "D"
               MOVE 0 TO WS-PTR
           END-IF.
