      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_6-4
      *> rules: [2014-GR-8.8.1.3.6-4, 2002-GR-8.8.1.3.6-4]
      *> accept: [2002, 2014]
      *> requires: [A.3-46, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.6 GR4 (Standard arithmetic). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGZZ.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 0.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 3.
       01 X PIC 9(3) VALUE 5.
       01  X-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE X = A ** B
               ON SIZE ERROR
                   DISPLAY "SIZE [" FUNCTION EXCEPTION-STATUS "]"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY "X=" X-E
      *> Both have to be zero: 0 ** 3 is 0 * 0 * 0, and no exception
      *> condition exists.
           COMPUTE X = A ** C
               ON SIZE ERROR
                   DISPLAY "SIZE [" FUNCTION EXCEPTION-STATUS "]"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY "X=" X-E
           STOP RUN.
