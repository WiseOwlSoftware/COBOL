      *>--- conformance-case
      *> id: call-85-using-by-reference-function
      *> rules: [1985-SR-X.5.2.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: call-85-using-by-reference-function-ok
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR4: identifier-2 shall not be a
      *> function-identifier. It is one, BY REFERENCE. The control
      *> passes the item itself. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALFR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "CALFRS" USING FUNCTION UPPER-CASE (W).
           STOP RUN.
       END PROGRAM CALFR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALFRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(3).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALFRS.
