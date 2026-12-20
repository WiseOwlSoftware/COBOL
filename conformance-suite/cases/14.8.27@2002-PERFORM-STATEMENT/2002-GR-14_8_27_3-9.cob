      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-9
      *> rules: [2002-GR-14.8.27.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR9 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I   PIC 99 VALUE 0.
       01 J   PIC 99 VALUE 0.
       01 CNT PIC 99 VALUE 0.
       01  I-E PIC Z9.
       01  CNT-E PIC Z9.
       01  J-E PIC Z9.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I = 3
               ADD 1 TO CNT
           END-PERFORM
           MOVE I TO I-E
           MOVE CNT TO CNT-E
           DISPLAY "I=" I-E " CNT=" CNT-E
           MOVE 0 TO CNT
           PERFORM WITH TEST AFTER
                   VARYING J FROM 1 BY 1 UNTIL J = 3
               ADD 1 TO CNT
           END-PERFORM
           MOVE J TO J-E
           MOVE CNT TO CNT-E
           DISPLAY "J=" J-E " CNT=" CNT-E
           STOP RUN.
