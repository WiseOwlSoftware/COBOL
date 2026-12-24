      *>--- conformance-case
      *> id: 2014-SR-14_9_2_2-6
      *> rules: [2014-SR-14.9.2.2-6]
      *> accept: [2014]
      *> requires: [2014-A.4.3, 2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.2.2 SR6 (ADD statement). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR6KINDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 GROUP-USAGE NATIONAL.
          05 Q PIC 9(3) VALUE 7.
       01 N2 GROUP-USAGE NATIONAL.
          05 Q PIC 9(3) VALUE 2.
       01 ST TYPEDEF STRONG.
          05 S PIC 9(3).
       01 S1 TYPE ST.
       01 S2 TYPE ST.
       01 V1.
          05 D PIC X DYNAMIC LENGTH LIMIT 4.
          05 V PIC 9(3) VALUE 4.
       01 V2.
          05 E OCCURS DYNAMIC.
             10 EE PIC X.
          05 V PIC 9(3) VALUE 1.
       01 TB.
          05 R OCCURS 2.
             10 W PIC 9(3) VALUE 5.
       01 OUT1.
          05 W PIC 9(3) VALUE 1.
       01 ED PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD CORR N1 TO N2.
           MOVE Q OF N2 TO ED.
           DISPLAY "NATIONAL " ED.
           MOVE 3 TO S OF S1.
           MOVE 6 TO S OF S2.
           ADD CORR S1 TO S2.
           MOVE S OF S2 TO ED.
           DISPLAY "STRONG " ED.
           ADD CORR V1 TO V2.
           MOVE V OF V2 TO ED.
           DISPLAY "VARLEN " ED.
           ADD CORR R (2) TO OUT1.
           MOVE W OF OUT1 TO ED.
           DISPLAY "ELEMENT " ED.
           STOP RUN.
