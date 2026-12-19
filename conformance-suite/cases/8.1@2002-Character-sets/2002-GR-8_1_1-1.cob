      *>--- conformance-case
      *> id: 2002-GR-8_1_1-1
      *> rules: [2002-GR-8.1.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 GR1 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 8.1.1 GR1: bytes to represent characters in the alphanumeric
      *> coded character set shall be the same for all characters in
      *> that coded character set; what the text leaves to the
      *> implementor, which this test does not show: 8.1.1 p2 lets
      *> literals hold characters 'consistent with the characters the
      *> implementor allows'; the coded character set and its byte width
      *> are the implementor's. '%' is not in Table 2, so only
      *> repertoire characters are portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSZ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1      PIC 9(4).
       01  N2      PIC 9(4).
       01  N3      PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N1 = FUNCTION BYTE-LENGTH("A")
           COMPUTE N2 = FUNCTION BYTE-LENGTH("*")
           COMPUTE N3 = FUNCTION BYTE-LENGTH("A*Z")
           IF N1 = N2
               DISPLAY "SAME BYTES FOR A AND *"
           ELSE
               DISPLAY "DIFFERENT BYTES"
           END-IF
           IF N3 = 3 * N1
               DISPLAY "THREE CHARS THREE TIMES ONE"
           ELSE
               DISPLAY "NOT PROPORTIONAL"
           END-IF
           STOP RUN.
