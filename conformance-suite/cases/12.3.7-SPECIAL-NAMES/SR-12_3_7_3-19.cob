      *>--- conformance-case
      *> id: SR-12_3_7_3-19
      *> rules: [SR-12.3.7.3-19, 2014-SR-12.3.6.2-19]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR19 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:12.3.6.2 SR19 is the same rule: a hexadecimal literal-7 is
      *> legal with the PICTURE SYMBOL phrase. Fails if a compiler
      *> refuses it with the phrase too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURHEX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS X"24" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT     PIC U9.99.
       01 SRC     PIC 9V99 VALUE 1.50.
       01  FN-LENGTH-E1 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE SRC TO AMT
           DISPLAY AMT(2:4)
           MOVE FUNCTION LENGTH (AMT) TO FN-LENGTH-E1
           DISPLAY FN-LENGTH-E1
           STOP RUN.
