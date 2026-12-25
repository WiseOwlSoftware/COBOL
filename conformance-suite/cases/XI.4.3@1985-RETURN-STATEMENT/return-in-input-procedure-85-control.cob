      *>--- conformance-case
      *> id: return-in-input-procedure-85-control
      *> rules: [1985-SR-XI.4.3.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of return-in-input-procedure-85:
      *> the same program with CONTINUE in place of the marked statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTINP-C.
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
           CONTINUE.
       OUT-S SECTION.
       O1.
           RETURN SW AT END DISPLAY "NO RECORD".
