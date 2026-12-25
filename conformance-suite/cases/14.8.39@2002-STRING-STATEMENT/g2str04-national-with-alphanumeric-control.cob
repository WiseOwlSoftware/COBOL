      *>--- conformance-case
      *> id: g2str04-national-with-alphanumeric-control
      *> rules: [2002-SR-14.8.39.2-1, 2014-SR-14.9.39.2-1,
      *>    SR-14.9.43.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of g2str04-national-with-alphanumeric: every sending
      *> operand is of class national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2STR06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NR              PIC N(6).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO NR
           STRING N"AB" N"CD" DELIMITED BY SIZE INTO NR
           DISPLAY FUNCTION DISPLAY-OF(NR)
           STOP RUN.
