      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-2-2-ok
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_2_2-2-2: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALWSK.
      * SR2: ANY LENGTH in WORKING-STORAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC X.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION USING L.
           EXIT PROGRAM.
       END PROGRAM SUBK.
       END PROGRAM ALWSK.
