      *>--- conformance-case
      *> id: 2002-GR-15_1-6
      *> rules: [2002-GR-15.1-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.1 GR6 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: 15.1
      *> GR6 'Index functions. These are of the class and category
      *> index' governs intrinsic functions (MAX/MIN with index args:
      *> 'Index | Index'); the test calls a user-defined function; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDE".
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 W1 USAGE INDEX.
       01 W2 USAGE INDEX.
       PROCEDURE DIVISION.
           SET IX TO 2
           SET W1 TO IX
           SET IX TO 4
           SET W2 TO IX
           SET IX TO 1
           SET IX TO FUNCTION MAX(W1 W2)
           DISPLAY ELT(IX)
           SET IX TO FUNCTION MIN(W1 W2)
           DISPLAY ELT(IX)
           STOP RUN.
       END PROGRAM MAINP.
