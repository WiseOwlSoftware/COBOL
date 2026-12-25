      *>--- conformance-case
      *> id: argument-count-none-for-a-formal
      *> rules: [SR-14.8.2.1-p1, 2014-SR-14.8.1-p1, 2002-SR-14.7.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: argument-count-none-for-a-formal-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.1 (§2014:14.8.1, §2002:14.7.1): "The number of
      *> arguments in the activating element shall be equal to the number
      *> of formal parameters in the activated element", but for trailing
      *> OPTIONAL ones. The marked CALL has no USING phrase, and ARGNONES
      *> has one formal parameter, not OPTIONAL. Fails if the number is
      *> compared only where a USING phrase is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "ARGNONES" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGNONES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION USING X.
       SUB-P.
           DISPLAY X.
       END PROGRAM ARGNONES.
       END PROGRAM ARGNONE.
