      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_104
      *> rules: [2002-GR-14.5.12.1.5-T14.104]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: No OPTIONS ARITHMETIC IS STANDARD is given, and
      *> FLOAT-LONG operands force native arithmetic anyway (8.8.1.3).
      *> Under native arithmetic the size error, and so EC-SIZE-
      *> UNDERFLOW, arises from A * A only if the implementor checks the
      *> intermediate range. So the expected UNDERFLOW depends on the
      *> implementor; GnuCOBOL's NO UNDERFLOW does not break a 2002
      *> rule.
      *> §2002:14.5.12.1.5 Table 14 row 104 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-UNDERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE FLOAT-LONG VALUE 1.0E-10.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UF-SECTION SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-UNDERFLOW.
       UF-PARA.
           DISPLAY "UNDERFLOW"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           PERFORM 20 TIMES
               COMPUTE A = A * A
           END-PERFORM
           DISPLAY "NO UNDERFLOW"
           STOP RUN.
