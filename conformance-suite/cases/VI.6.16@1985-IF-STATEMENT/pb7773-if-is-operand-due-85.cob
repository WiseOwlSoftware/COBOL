      *>--- conformance-case
      *> id: pb7773-if-is-operand-due-85
      *> rules: [1985-FMT-VI.6.16.2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-FMT-VI_6_16_2
      *> source-format: fixed
      *>---
      *> After "identifier IS NOT" the 1985 conditions print a
      *> relational operator, a class or a sign. IS OMITTED is an
      *> element of 2002, and 1985 reserves OMITTED for the LABEL
      *> RECORDS clause, so the message does not name it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7773D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF N IS NOT.
               DISPLAY "END".
           STOP RUN.
