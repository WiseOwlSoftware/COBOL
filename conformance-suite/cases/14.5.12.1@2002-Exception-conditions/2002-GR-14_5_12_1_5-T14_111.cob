      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_111
      *> rules: [2002-GR-14.5.12.1.5-T14.111]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 111 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SMRET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SFWORK".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RETURN.
       D1-P.
           DISPLAY "EXC " FUNCTION EXCEPTION-STATUS (1:20).
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P.
           DISPLAY "AFTER SORT".
           STOP RUN.
       IN-P SECTION.
       I1.
           MOVE "A" TO SR.
           RELEASE SR.
       OUT-P SECTION.
       O1.
           RETURN SF AT END DISPLAY "END0" END-RETURN.
           DISPLAY "REC " SR (1:1).
           RETURN SF AT END DISPLAY "END1" END-RETURN.
           RETURN SF AT END DISPLAY "END2" END-RETURN.
           DISPLAY "NOT REACHED".
