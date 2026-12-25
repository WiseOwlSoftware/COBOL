      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-7
      *> rules: [2002-GR-14.8.21.3-7, 2014-GR-14.9.21.3-8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.21.3 GR7 (INSPECT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The last two lines: GR7 e), the implied one character operand
      *> of CHARACTERS "participates in the cycle". In ABCAB the operand
      *> before it matches AB twice, so CHARACTERS counts C alone. A
      *> compiler that counts every character gives 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS PIC X(5) VALUE "AABAB".
       01 W2 PIC X(5) VALUE "ABCAB".
       01 W3 PIC X(5) VALUE "ABCAB".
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
           INSPECT W3 TALLYING C1 FOR ALL "AB" C2 FOR CHARACTERS.
           MOVE C1 TO C1-E
           DISPLAY "C1=" C1-E.
           MOVE C2 TO C2-E
           DISPLAY "C2=" C2-E.
           STOP RUN.
