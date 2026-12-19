      *>--- conformance-case
      *> id: AR-15_72_3-2
      *> rules: [AR-15.72.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.72.3 AR2 (ORD-MIN function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:15.72.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: The draft's result rested on the native
      *> collating order of A, B, C, which is implementor-defined; fix
      *> the order with a program collating sequence C<A<B so
      *> ORD-MIN("B" "A" "C") = 3. (§2023:15.72.4 RV1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMINW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS ALPH.
       SPECIAL-NAMES.
           ALPHABET ALPH IS "C" "A" "B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION ORD-MIN("B" "A" "C")
           MOVE N TO N-E
           DISPLAY N-E
           COMPUTE N = FUNCTION ORD-MIN("Q")
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
