      *>--- conformance-case
      *> id: 2002-SR-14_6_6-2-legal
      *> rules: [2002-SR-14.6.6-2, 2014-SR-14.7.6-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-4, 2002-B.3-5, 2014-A.3-10, 2014-A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.6 SR2 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 9(12)V9(19) VALUE 1.
       01 K  USAGE BINARY-DOUBLE VALUE 5.
       01 FL USAGE FLOAT-LONG VALUE 2.
       01 I12 PIC 9(12).
       PROCEDURE DIVISION.
           ADD K TO A
           ADD FL TO A
           MOVE A TO I12
           DISPLAY I12
           STOP RUN.
