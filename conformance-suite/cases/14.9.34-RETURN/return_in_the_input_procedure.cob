      *>--- conformance-case
      *> id: return_in_the_input_procedure
      *> rules: [GR-14.9.34.4-1, 2014-GR-14.9.32.3-1,
      *>    2002-GR-14.8.32.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.34.4 GR1 (§2014:14.9.32.3 GR1, §2002:14.8.32.3 GR1):
      *> "A RETURN statement may be executed only when it is within the
      *> range of an output procedure being executed by a MERGE or SORT
      *> statement that references file-name-1. If it is executed at any
      *> other time, the EC-FLOW-RETURN exception condition is set to
      *> exist." The RETURN of SF is in the input procedure of its own
      *> SORT. The USE procedure displays the condition and ends the run
      *> unit.
      *> A compiler that asks only whether a SORT of the file is being
      *> executed shows one of the phrases and AFTER THE RETURN.
       >>TURN EC-FLOW-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETINPP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "retinpp.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RETURN.
       H-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S
           DISPLAY "SORTED"
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE "AAA" TO SR
           RELEASE SR
           DISPLAY "IN"
           RETURN SF AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "A RECORD"
           END-RETURN
           DISPLAY "AFTER THE RETURN".
       OUT-S SECTION.
       OUT-P.
           DISPLAY "OUTPUT PROCEDURE".
