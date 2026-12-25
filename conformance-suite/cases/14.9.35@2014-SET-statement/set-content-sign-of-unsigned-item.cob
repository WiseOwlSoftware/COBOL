      *>--- conformance-case
      *> id: set-content-sign-of-unsigned-item
      *> rules: [2014-SR-14.9.35.2-31]
      *> flag: {kind: syntax, at: [2014]}
      *> control: set-content-sign-of-unsigned-item-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.2 SR31 a). Identifier-14 of the marked SET
      *> statement is an unsigned numeric item, and the SIGN phrase is
      *> specified. The 2023 text has no such sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET CONTENT OF U TO FARTHEST-FROM-ZERO SIGN POSITIVE
           DISPLAY "DONE".
           STOP RUN.
