      *>--- conformance-case
      *> id: pb7773-occurs-integer-due-85
      *> rules: [1985-FMT-VI.5.8.2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-FMT-VI_5_8_2
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.2 prints an integer after OCCURS in both formats.
      *> OCCURS DYNAMIC is an element of 2014, and 1985 reserves DYNAMIC
      *> for the ACCESS MODE clause, so the message does not name it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7773C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         05  E PIC 99 OCCURS TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END".
           STOP RUN.
