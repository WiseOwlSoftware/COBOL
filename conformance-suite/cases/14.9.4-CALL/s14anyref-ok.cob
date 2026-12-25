      *>--- conformance-case
      *> id: s14anyref-ok
      *> rules: [2002-SR-14.8.4.2-10, 2014-SR-14.9.4.2-11,
      *>    SR-14.9.4.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14anyref:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYREF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14ANYREFI-C" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYREFI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6).
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       MAIN.
           MOVE L TO W
           CALL "S14ANYREFL-C" USING BY REFERENCE W W
           DISPLAY W
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYREFL-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(6).
       01 N PIC X(6).
       PROCEDURE DIVISION USING M N.
       MAIN.
           CONTINUE
           GOBACK.
       END PROGRAM S14ANYREFL-C.
       END PROGRAM S14ANYREFI-C.
       END PROGRAM S14ANYREF-C.
