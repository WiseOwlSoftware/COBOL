      *>--- conformance-case
      *> id: validation-entry-of-an-any-length-item-ok
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of validation-entry-of-an-any-length-item: AL
      *> has a PICTURE of three characters. The entry of format 4 is
      *> an obsolete element from 2014 on, so its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEANYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "VEANYCS" USING ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEANYCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  AL PIC X(3).
<<         88  VALUE "AAA" IS INVALID.
       PROCEDURE DIVISION USING AL.
       MAIN-P.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM VEANYCS.
       END PROGRAM VEANYC.
