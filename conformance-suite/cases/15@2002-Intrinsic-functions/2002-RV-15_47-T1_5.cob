      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_5
      *> rules: [2002-RV-15.47-T1.5, 2014-RV-15.55.3-1,
      *>    2014-RV-15.55-T1.5, 2002-RV-15.5-T22.42]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47, table of types: national arguments, a national
      *> result. The national program collating sequence is an
      *> alphabet of literals that puts D before C, B and A, so of
      *> ABC and ABD the greater is ABC, whatever the native order.
      *> The function is an operand of STRING, whose operands are all
      *> national if one of them is, so its result is of class
      *> national and has the three characters of the argument it
      *> names. Both orders of the arguments are given.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATMAX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(3) VALUE N"ABC".
       01 N2 PIC N(3) VALUE N"ABD".
       01 A PIC N(5) VALUE ALL N"-".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING N"C" DELIMITED BY SIZE
               FUNCTION MAX (N1 N2) DELIMITED BY SIZE
               INTO A
           END-STRING
           IF A = N"CABC-"
               DISPLAY "FIRST ORDER OK"
           ELSE
               DISPLAY "FIRST ORDER WRONG"
           END-IF
           MOVE ALL N"-" TO A
           STRING FUNCTION MAX (N2 N1) DELIMITED BY SIZE INTO A
           END-STRING
           IF A = N"ABC--"
               DISPLAY "OTHER ORDER OK"
           ELSE
               DISPLAY "OTHER ORDER WRONG"
           END-IF
           STOP RUN.
