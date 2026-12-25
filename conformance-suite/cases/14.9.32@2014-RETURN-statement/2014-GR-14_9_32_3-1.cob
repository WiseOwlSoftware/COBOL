      *>--- conformance-case
      *> id: 2014-GR-14_9_32_3-1
      *> rules: [2014-GR-14.9.32.3-1, GR-14.9.34.4-1, FMT-14.9.40.2,
      *>    GR-14.9.34.4-3, 2014-GR-14.6.12.1.5-T14.27, GR-14.6.13.1.6-T13.38,
      *>    2002-GR-14.8.32.3-1, 2002-GR-14.5.12.1.5-T14.22]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.32.3 GR1 (RETURN statement). An output test: the
      *> program must translate and run and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *>
      *> A RETURN executed when it is not "within the range of an
      *> output procedure being executed by a MERGE or SORT statement
      *> that references file-name" sets EC-FLOW-RETURN. The RETURN of
      *> SA runs in the output procedure of the SORT of SA. The RETURN
      *> of SB runs there too, while no MERGE or SORT of SB executes:
      *> the condition, a fatal one, runs the USE procedure, and
      *> RESUME goes on after that RETURN, neither of whose phrases
      *> runs. STANDARD-1 orders A before B in the MERGE.
       >>TURN EC-FLOW-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RT1OTH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS A7.
       SPECIAL-NAMES.
           ALPHABET A7 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO "rt1a.srt".
           SELECT SB ASSIGN TO "rt1b.srt".
           SELECT M1F ASSIGN TO "rt1m1.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT M2F ASSIGN TO "rt1m2.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SA.
       01 RA PIC X.
       SD SB.
       01 RB PIC X.
       FD M1F.
       01 M1R PIC X.
       FD M2F.
       01 M2R PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RETURN.
       H1.
           DISPLAY "HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT M1F M2F
           MOVE "B" TO M1R
           WRITE M1R
           MOVE "A" TO M2R
           WRITE M2R
           CLOSE M1F M2F
           MERGE SB ON ASCENDING KEY RB USING M2F M1F
               OUTPUT PROCEDURE MOUT
           DISPLAY "MERGED"
           SORT SA ON ASCENDING KEY RA
               INPUT PROCEDURE INA OUTPUT PROCEDURE OUTA
           DISPLAY "DONE"
           STOP RUN.
       MOUT SECTION.
       MO1.
           RETURN SB AT END DISPLAY "END-1"
               NOT AT END DISPLAY "GOT=" RB END-RETURN
           RETURN SB AT END DISPLAY "END-2"
               NOT AT END DISPLAY "GOT=" RB END-RETURN.
       INA SECTION.
       INA1.
           MOVE "K" TO RA
           RELEASE RA.
       OUTA SECTION.
       OUTA1.
           RETURN SA AT END DISPLAY "A-END"
               NOT AT END DISPLAY "A-GOT=" RA END-RETURN
           DISPLAY "OTHER"
           RETURN SB AT END DISPLAY "B-END"
               NOT AT END DISPLAY "B-GOT" END-RETURN.
