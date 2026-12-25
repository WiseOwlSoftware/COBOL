      *>--- conformance-case
      *> id: release_in_the_output_procedure
      *> rules: [GR-14.9.32.4-1, 2014-GR-14.9.30.3-1,
      *>    2002-GR-14.8.30.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.32.4 GR1 (§2014:14.9.30.3 GR1, §2002:14.8.30.3 GR1):
      *> "A RELEASE statement may be executed only when it is within the
      *> range of an input procedure being executed by a SORT statement
      *> that references the file-name associated with record-name-1. If
      *> it is executed at any other time, the EC-FLOW-RELEASE exception
      *> condition is set to exist."
      *> The RELEASE of SR in the output procedure of the SORT of SF is
      *> within the range of an output procedure, not of an input
      *> procedure. The USE procedure displays the condition and ends
      *> the run unit.
      *> A compiler that asks only whether a SORT of the file is being
      *> executed shows AFTER THE RELEASE.
       >>TURN EC-FLOW-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOUTP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "reloutp.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-RELEASE.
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
           MOVE 111 TO SR
           RELEASE SR.
       OUT-S SECTION.
       OUT-P.
           RETURN SF AT END DISPLAY "NO RECORD"
           END-RETURN
           DISPLAY "OUT"
           MOVE 222 TO SR
           RELEASE SR
           DISPLAY "AFTER THE RELEASE".
