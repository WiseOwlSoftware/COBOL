      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-5
      *> rules: [2002-SR-13.16.58.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR5 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPABB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) COMP VALUE 1234.
       01 B PIC S9(4) COMPUTATIONAL VALUE 1234.
       01 C PIC 9(4).
       01  C-E PIC ZZZ9.
       PROCEDURE DIVISION.
           ADD 1 TO A
           ADD 1 TO B
           MOVE A TO C
           MOVE C TO C-E
           DISPLAY C-E
           IF A = B
              AND FUNCTION BYTE-LENGTH(A) =
                  FUNCTION BYTE-LENGTH(B)
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
