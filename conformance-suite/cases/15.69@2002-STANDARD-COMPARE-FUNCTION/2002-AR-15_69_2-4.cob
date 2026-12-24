      *>--- conformance-case
      *> id: 2002-AR-15_69_2-4
      *> rules: [2002-AR-15.69.2-4]
      *> accept: [2002]
      *> requires: [A.3-25]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.69.2 4): "If ordering-name-1 is not specified, the
      *> default ordering table 'ISO14651_2002_TABLE1' specified in
      *> ISO/IEC 14651:2001 shall be used." That table orders the
      *> base letters a, b, c whatever their case, so "a" is less
      *> than "B" and "B" less than "c". The program collating
      *> sequence, STANDARD-1, has "B" before "a": the function does
      *> not use it, and the relation condition does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCDEF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION STANDARD-COMPARE ("a" "B") = "<"
               DISPLAY "A BEFORE B OK"
           ELSE
               DISPLAY "A BEFORE B WRONG"
           END-IF
           IF FUNCTION STANDARD-COMPARE ("B" "c") = "<"
               DISPLAY "B BEFORE C OK"
           ELSE
               DISPLAY "B BEFORE C WRONG"
           END-IF
           IF FUNCTION STANDARD-COMPARE ("c" "B") = ">"
               DISPLAY "C AFTER B OK"
           ELSE
               DISPLAY "C AFTER B WRONG"
           END-IF
           IF X-B < "a"
               DISPLAY "COLLATING SEQUENCE OK"
           ELSE
               DISPLAY "COLLATING SEQUENCE WRONG"
           END-IF
           STOP RUN.
