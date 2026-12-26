      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3_1-2
      *> rules: [2002-SR-8.3.1.1.3.1-2, 2014-SR-8.3.1.1.3.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.3.1 SR2 (Reserved words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A is 17, so - A + 20 is 3: a unary minus that is dropped gives
      *> 37.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 0.
       01 B PIC 9(4) VALUE 0.
       01 C PIC X(4) VALUE "AB" & "CD".
       01  A-E PIC ZZZ9.
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE A = (2 + 3) * 4 - 6 / 2 ** 1 *> COMMENT HERE
           COMPUTE B = - (- A) + 1
           MOVE A TO A-E
           DISPLAY A-E
           MOVE B TO B-E
           DISPLAY B-E
           COMPUTE B = - A + 20
           MOVE B TO B-E
           DISPLAY B-E
           DISPLAY C
           IF A >= 17 AND A <= 17 AND A > 16 AND A < 18 AND A = 17
               DISPLAY "REL OK"
           END-IF
           STOP RUN.
