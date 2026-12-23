      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_101
      *> rules: [2002-GR-14.5.12.1.5-T14.101,
      *>    2014-GR-14.6.12.1.5-T14.112]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 101 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-IMP CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECSIZEIMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(2) VALUE 0.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X = 100
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
