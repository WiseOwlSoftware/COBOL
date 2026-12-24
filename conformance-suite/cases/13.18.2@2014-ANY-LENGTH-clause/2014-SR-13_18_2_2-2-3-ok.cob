      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-2-3-ok
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_2_2-2-3: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAINK.
      * 2014 13.18.2.2 SR2: ANY LENGTH on an elementary item that is
      * not at level 1. Refused.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "MAIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 L PIC X.
       PROCEDURE DIVISION USING G.
           EXIT PROGRAM.
       END PROGRAM SUBK.
       END PROGRAM ALMAINK.
