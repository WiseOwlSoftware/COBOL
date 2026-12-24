      *>--- conformance-case
      *> id: 1985-GR-III_2-p143
      *> rules: [1985-GR-III.2-p143]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p143 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p143 (Amendment 1): an integer function returns a
      * numeric value with all digits right of the decimal point
      * zero, and is usable where an integer argument is required.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P143.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9V99.
       01  W PIC X(5) VALUE "HELLO".
       01  C PIC X.
       01  X-E PIC Z9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X = FUNCTION INTEGER (2.75).
           MOVE X TO X-E
           DISPLAY "INTEGER " X-E.
           COMPUTE X = FUNCTION LENGTH (W).
           MOVE X TO X-E
           DISPLAY "LENGTH " X-E.
           MOVE FUNCTION CHAR (FUNCTION ORD ("A")) TO C.
           DISPLAY "CHAR-ORD " C.
           IF FUNCTION INTEGER (2.75) = 2 AND
              FUNCTION LENGTH (W) = 5 AND C = "A"
               DISPLAY "P143 OK"
           ELSE
               DISPLAY "P143 FAIL".
           STOP RUN.
