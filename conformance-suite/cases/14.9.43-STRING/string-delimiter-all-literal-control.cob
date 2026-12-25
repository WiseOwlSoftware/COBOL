      *>--- conformance-case
      *> id: string-delimiter-all-literal-control
      *> rules: [SR-14.9.43.3-2, 2014-SR-14.9.39.2-2,
      *>    2002-SR-14.8.39.2-2, 1985-SR-VI.6.25.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of string-delimiter-all-literal: literal-2 is not a
      *> figurative constant. CD and then A are stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRDAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO WS-A
           STRING "CD" DELIMITED BY SIZE "AB" DELIMITED BY "B"
               INTO WS-A
           END-STRING
           DISPLAY WS-A
           STOP RUN.
