      *>--- conformance-case
      *> id: 1985-GR-VI_6_18_4-8
      *> rules: [1985-GR-VI.6.18.4-8, 1985-FMT-VI.6.18.2,
      *>    2002-GR-14.8.21.3-8, 2014-GR-14.9.21.3-9]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.4 GR8 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> T10 and T11: CHARACTERS with a delimiter that does not occur:
      *> BEFORE is as though not written, 9; AFTER is never eligible, 0.
      *> T12 and T13: the delimiter "A" is the first character of W. The
      *> portion before it is empty, 0; the portion after it is the
      *> other eight characters. Fails if a delimiter at the leftmost
      *> position is taken as not found: 9 and 0.
      *> R5: the first "C" of ABCBB, at 3, is found before the first
      *> cycle, so the B at 2 stays although the A before it becomes C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPBA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W  PIC X(9).
       01  W2 PIC X(7) VALUE "XAYAXAY".
       01  W3 PIC X(5).
       01  C1 PIC 99.
       01  C1-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCABCABC" TO W.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A".
           MOVE C1 TO C1-E
           DISPLAY "T1 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" BEFORE "C".
           MOVE C1 TO C1-E
           DISPLAY "T2 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" AFTER "C".
           MOVE C1 TO C1-E
           DISPLAY "T3 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" BEFORE "Z".
           MOVE C1 TO C1-E
           DISPLAY "T4 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" AFTER "Z".
           MOVE C1 TO C1-E
           DISPLAY "T5 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR CHARACTERS BEFORE "B".
           MOVE C1 TO C1-E
           DISPLAY "T6 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR CHARACTERS AFTER "B".
           MOVE C1 TO C1-E
           DISPLAY "T7 " C1-E.
           MOVE 0 TO C1.
           INSPECT W2 TALLYING C1 FOR ALL "A" AFTER "X" BEFORE "Y".
           MOVE C1 TO C1-E
           DISPLAY "T8 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" BEFORE "CA".
           MOVE C1 TO C1-E
           DISPLAY "T9 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR CHARACTERS BEFORE "Z".
           MOVE C1 TO C1-E
           DISPLAY "T10 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR CHARACTERS AFTER "Z".
           MOVE C1 TO C1-E
           DISPLAY "T11 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR CHARACTERS BEFORE "A".
           MOVE C1 TO C1-E
           DISPLAY "T12 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR CHARACTERS AFTER "A".
           MOVE C1 TO C1-E
           DISPLAY "T13 " C1-E.
           INSPECT W REPLACING ALL "A" BY "Z" AFTER "C".
           DISPLAY "R1 " W.
           MOVE "ABCABCABC" TO W.
           INSPECT W REPLACING CHARACTERS BY "*" BEFORE "C".
           DISPLAY "R2 " W.
           MOVE "AACAC" TO W3.
           INSPECT W3 REPLACING ALL "A" BY "C" BEFORE "C".
           DISPLAY "R3 " W3.
           MOVE "ABABA" TO W3.
           INSPECT W3 REPLACING ALL "A" BY "Q" AFTER "Z".
           DISPLAY "R4 " W3.
           MOVE "ABCBB" TO W3.
           INSPECT W3 REPLACING ALL "A" BY "C"
                                ALL "B" BY "Y" AFTER "C".
           DISPLAY "R5 " W3.
           STOP RUN.
