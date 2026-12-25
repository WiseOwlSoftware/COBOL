      *>--- conformance-case
      *> id: return-in-input-procedure-85
      *> rules: [1985-SR-XI.4.3.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: return-in-input-procedure-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.3.3 SR3: "A RETURN statement may only be used within
      *> the range of an output procedure associated with a SORT or MERGE
      *> statement for file-name-1." The marked RETURN is in the range of
      *> the input procedure of the SORT statement for SW. A compiler
      *> that accepts either procedure of the statement accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTINP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTINP.srt".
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
<<         RETURN SW AT END CONTINUE.
       OUT-S SECTION.
       O1.
           RETURN SW AT END DISPLAY "NO RECORD".
