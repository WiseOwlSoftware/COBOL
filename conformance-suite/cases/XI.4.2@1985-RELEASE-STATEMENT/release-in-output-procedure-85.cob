      *>--- conformance-case
      *> id: release-in-output-procedure-85
      *> rules: [1985-SR-XI.4.2.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: release-in-output-procedure-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.2.3 SR2: "A RELEASE statement may be used only within
      *> the range of an input procedure associated with a SORT
      *> statement for the file-name whose sort-merge file description
      *> entry contains record-name-1." The marked RELEASE is in the
      *> range of the output procedure of that SORT statement. A
      *> compiler that accepts either procedure of the statement accepts
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLOUTP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RLOUTP.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC X(4).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       M1.
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IN-S
               OUTPUT PROCEDURE OUT-S.
           DISPLAY "DONE".
           STOP RUN.
       IN-S SECTION.
       I1.
           MOVE "AAAA" TO SR.
           RELEASE SR.
       OUT-S SECTION.
       O1.
           RETURN SW AT END DISPLAY "NO RECORD".
<<         RELEASE SR.
