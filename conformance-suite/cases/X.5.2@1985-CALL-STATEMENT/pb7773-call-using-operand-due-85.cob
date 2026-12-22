      *>--- conformance-case
      *> id: pb7773-call-using-operand-due-85
      *> rules: [1985-FMT-X.5.2.2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-GR-X_5_2_4-2
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.2 prints identifiers after USING, BY REFERENCE
      *> and BY CONTENT. The 1985 CALL has no OMITTED, no BY VALUE, no
      *> literal and no expression among the arguments, so the message
      *> for a missing argument names none of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7773A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "SUBPROG" USING.
           STOP RUN.
