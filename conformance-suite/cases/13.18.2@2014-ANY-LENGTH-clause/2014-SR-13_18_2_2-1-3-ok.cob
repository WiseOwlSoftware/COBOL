      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-1-3-ok
      *> rules: [SR-13.18.2.3-1, 2014-SR-13.18.2.2-1,
      *>    2002-SR-13.16.2.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_2_2-1-3: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNOPICK.
      * SR1: no PICTURE clause.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           EXIT PROGRAM.
       END PROGRAM SUBK.
       END PROGRAM ALNOPICK.
