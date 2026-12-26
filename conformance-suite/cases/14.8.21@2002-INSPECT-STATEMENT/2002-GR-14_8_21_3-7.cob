      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-7
      *> rules: [2002-GR-14.8.21.3-7, 2014-GR-14.9.21.3-8,
      *>    GR-14.9.22.4-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.21.3 GR7 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The last two statements have CHARACTERS before ALL: the operands
      *> "are considered in the order they are specified", and the implied
      *> operand of CHARACTERS matches at every position, so ALL gets
      *> nothing. A compiler that tries ALL first gives C2= 3 and XY*XY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS PIC X(5) VALUE "AABAB".
       01 W2 PIC X(5) VALUE "ABCAB".
       01 C1 PIC 9(2) VALUE 0.
       01 C2 PIC 9(2) VALUE 0.
       01  C1-E PIC Z9.
       01  C2-E PIC Z9.
       PROCEDURE DIVISION.
           INSPECT WS TALLYING C1 FOR ALL "AB" C2 FOR ALL "A".
           MOVE C1 TO C1-E
           DISPLAY "C1=" C1-E.
           MOVE C2 TO C2-E
           DISPLAY "C2=" C2-E.
           INSPECT W2 REPLACING ALL "AB" BY "XY" CHARACTERS BY "*".
           DISPLAY W2.
           MOVE 0 TO C1 C2.
           INSPECT WS TALLYING C1 FOR CHARACTERS C2 FOR ALL "A".
           MOVE C1 TO C1-E
           DISPLAY "C1=" C1-E.
           MOVE C2 TO C2-E
           DISPLAY "C2=" C2-E.
           MOVE "ABCAB" TO W2.
           INSPECT W2 REPLACING CHARACTERS BY "*" ALL "AB" BY "XY".
           DISPLAY W2.
           STOP RUN.
