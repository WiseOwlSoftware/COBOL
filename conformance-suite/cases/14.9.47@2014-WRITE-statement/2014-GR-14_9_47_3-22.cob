      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-22
      *> rules: [2014-GR-14.9.47.3-22, GR-14.9.51.4-25,
      *>    2002-GR-14.8.47.3-21, 2014-GR-13.18.34.3-8,
      *>    GR-13.18.34.4-8, SR-14.9.51.3-17]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.3-37-line, A.3-37-page, A.4.11]
      *> source-format: fixed
      *>---
      *> ADVANCING PAGE, §2023:14.9.51.4 GR25 g and h (§2014:14.9.47.3
      *> GR22 and §2002:14.8.47.3 GR21 likewise): "the record is
      *> presented on the logical page before or after (depending on
      *> the phrase used) the device is repositioned to the next
      *> logical page" when the file has a LINAGE clause, and "on the
      *> physical page before or after (depending on the phrase used)
      *> the device is repositioned to the next physical page" when it
      *> has none.
      *> What an advance leaves in the file is the implementor's;
      *> A.3-37-line and A.3-37-page in requires say that it is one
      *> line end for a line, and one form feed for a page in a file
      *> without a LINAGE clause. The program reads each file back one
      *> character at a time and shows what stands from the letter A to
      *> the letter D: the letters, / for a line feed and ^ for a form
      *> feed. Any other character is passed over.
      *> P has no LINAGE clause. B is presented after the page is
      *> turned, C before it is turned again, and D follows.
      *>   => A^BC^D
      *> PL has logical pages of 5 lines and no margins. LINAGE-COUNTER
      *> is 1 at the OPEN, so A is on line 2. B is on the first line of
      *> the next page, line 6 of the file: four line ends. C is on the
      *> same line, and D on the first line of the third page, line 11:
      *> five.
      *>   => A////BC/////D, with LINAGE-COUNTER 1 after B and after C.
      *> Fails when PAGE is ignored; when BEFORE turns the page first
      *> (A^B^CD); when AFTER presents the line first (AB^C^D); and
      *> when a file with a LINAGE clause gets a page of another
      *> length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AFTPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF ARE 11 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "aftpg.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT Q ASSIGN TO "aftpg.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT PL ASSIGN TO "aftpl.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT QL ASSIGN TO "aftpl.dat" ORGANIZATION IS SEQUENTIAL.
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
       01  LC PIC 9.
       01  LC-X PIC X.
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
           MOVE LINAGE-COUNTER OF PL TO LC
           MOVE LC TO LC-X
           DISPLAY "LC=" LC-X
           MOVE "C" TO PL-REC
           WRITE PL-REC BEFORE ADVANCING PAGE
           MOVE LINAGE-COUNTER OF PL TO LC
           MOVE LC TO LC-X
           DISPLAY "LC=" LC-X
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
