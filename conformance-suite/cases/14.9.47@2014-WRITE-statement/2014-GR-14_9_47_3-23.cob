      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-23
      *> rules: [2014-GR-14.9.47.3-23, GR-14.9.51.4-26,
      *>    2002-GR-14.8.47.3-22, 2002-GR-14.8.47.3-23]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.3-37-line, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.3 GR23 a (§2023:14.9.51.4 GR26 a and
      *> §2002:14.8.47.3 GR22 a likewise): on a page overflow with
      *> AFTER the device is repositioned to the first line of the next
      *> logical page and the record is presented there; "If the BEFORE
      *> phrase is specified, the logical record is presented and the
      *> device is repositioned to the first line that may be written on
      *> the next logical page."
      *> A logical page has 6 lines: a top margin of 1, a body of 4 and
      *> a bottom margin of 1. "/" is a line end (A.3-37-line).
      *>   A  line 2 of the file, body line 1; one line follows.
      *>   B  BEFORE 5 from body line 2: 7 passes the page size. B is
      *>      presented on line 3 and the device goes to line 8, the
      *>      first body line of the second page: five line ends, EOP.
      *>   C  line 8; one line follows.
      *>   D  AFTER 1 from body line 2: line 10, body line 3.
      *>   E  AFTER 2 from body line 3: 5 passes the page size. The
      *>      device goes to line 14, the first body line of the third
      *>      page, four line ends, and E is presented there: EOP.
      *> No WRITE stops on the line equal to the page size, where GR23 a
      *> and its first sentence do not agree.
      *> Fails when BEFORE repositions first and presents B on the next
      *> page, or AFTER presents E before it repositions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R67LN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-CR SYM-LF ARE 14 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Q ASSIGN TO "r67ln.prt" ORGANIZATION IS SEQUENTIAL.
           SELECT R ASSIGN TO "r67ln.prt" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD Q LINAGE IS 4 LINES LINES AT TOP 1 LINES AT BOTTOM 1.
       01 QR PIC X.
       FD R.
       01 RR PIC X.
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X VALUE "N".
       01 OUTL PIC X(30) VALUE SPACES.
       01 I PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT Q
           MOVE "A" TO QR
           WRITE QR BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "A EOP"
           END-WRITE
           MOVE "B" TO QR
           WRITE QR BEFORE ADVANCING 5 LINES
               AT END-OF-PAGE DISPLAY "B EOP"
           END-WRITE
           MOVE "C" TO QR
           WRITE QR BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "C EOP"
           END-WRITE
           MOVE "D" TO QR
           WRITE QR AFTER ADVANCING 1 LINE
               AT END-OF-PAGE DISPLAY "D EOP"
           END-WRITE
           MOVE "E" TO QR
           WRITE QR AFTER ADVANCING 2 LINES
               AT END-OF-PAGE DISPLAY "E EOP"
           END-WRITE
           CLOSE Q
           OPEN INPUT R
           PERFORM UNTIL EOF-SW = "Y"
               READ R
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM SHOW-CH
               END-READ
           END-PERFORM
           CLOSE R
           DISPLAY "LINES=" OUTL
           STOP RUN.
       SHOW-CH.
           EVALUATE RR
               WHEN SYM-CR CONTINUE
               WHEN SYM-LF MOVE "/" TO OUTL (I:1) ADD 1 TO I
               WHEN OTHER MOVE RR TO OUTL (I:1) ADD 1 TO I
           END-EVALUATE.
