      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_55
      *> rules: [2002-GR-14.5.12.1.5-T14.55]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 55 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVFL.
       >>TURN EC-OVERFLOW CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       OVF-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW.
       OVF-PARA.
           DISPLAY "EC-OVERFLOW RAISED".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           STRING "ABCDE" DELIMITED BY SIZE INTO T
           END-STRING
           DISPLAY T
           STOP RUN.
