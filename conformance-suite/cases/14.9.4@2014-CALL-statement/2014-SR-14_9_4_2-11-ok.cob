      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-11-ok
      *> rules: [2002-SR-14.8.4.2-10, 2014-SR-14.9.4.2-11,
      *>    SR-14.9.4.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_4_2-11: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11CM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           CALL "S11CI" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC X(3).
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
           MOVE L TO F
           CALL "S11CX" USING BY CONTENT F
           GOBACK.
       END PROGRAM S11CI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11CX COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY L
           GOBACK.
       END PROGRAM S11CX.
       END PROGRAM S11CM.
