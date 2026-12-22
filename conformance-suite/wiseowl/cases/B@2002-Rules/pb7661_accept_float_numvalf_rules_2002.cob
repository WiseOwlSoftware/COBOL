      *>--- conformance-case
      *> id: pb7661_accept_float_numvalf_rules_2002
      *> rules: [2002-DOC-B.1-1]
      *> accept: [2002]
      *> stdin: pb7661_accept_float_numvalf_rules_2002.txt
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7661 - AN ACCEPT INTO A FLOATING-POINT ITEM READS ITS
      *> RECORD BY THE EDITION'S NUMVAL-F ARGUMENT RULES. §2002:14.8.1.3
      *> GR1: "Any conversion of data required between the hardware
      *> device and the data item referenced by identifier-1 is defined
      *> by the implementor".
      *> WiseOwl COBOL's determination (docs/CONFORMANCE.md
      *> 2002-DOC-B.1-1, shared with DOC-A.1-1; the 2014-and-later twin
      *> is pb7661_accept_float_numvalf_rules): a floating-point
      *> receiver reads one record in the NUMVAL-F argument format, and
      *> a record that does not conform converts to zero with no
      *> exception. The format is
      *> the edition's. §2002:15.56.2 AR1: "n is one, two, or three
      *> digits representing the exponent", and its figure admits a
      *> space only around the sign, the significand, E and n, with the
      *> `. digit` alternative putting the digit at once after the
      *> point. §2014:15.64.2 AR1 allows "one, two, three, or four
      *> digits", and AR5: "Embedded spaces in argument-1 are ignored
      *> except between the first numeric digit and the last digit that
      *> precedes a letter 'E'".
      *> Each record is read twice, into FLOAT-LONG (L) and FLOAT-SHORT
      *> (S), and shown through PIC -ZZ9.999 (truncation keeps 0.100):
      *>   " . 5"     2014 on: 0.5 (the space precedes the first digit);
      *>              2002: zero (a space after the point is in error).
      *>   "2E+0 1"   2014 on: 20 (the space inside n is ignored);
      *>              2002: zero (the space ends n, the 1 is in error).
      *>   "1E-0001"  2014 on: 0.1 (a four-digit exponent);
      *>              2002: zero (a fourth exponent digit is in error).
      *>   "2.5E-001" every edition: 0.25 (the control).
      *> Why it can fail: the ACCEPT conversion took the 2014 rules at
      *> every edition, so at 2002 the first three records read 0.5, 20
      *> and 0.1 where the edition's format makes them not conform.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7661A2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL USAGE FLOAT-LONG.
       01 FS USAGE FLOAT-SHORT.
       01 SHOWN PIC -ZZ9.999.
       01 I PIC 9.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               ACCEPT FL
               MOVE FL TO SHOWN
               DISPLAY "L" I " " SHOWN
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               ACCEPT FS
               MOVE FS TO SHOWN
               DISPLAY "S" I " " SHOWN
           END-PERFORM
           STOP RUN.
