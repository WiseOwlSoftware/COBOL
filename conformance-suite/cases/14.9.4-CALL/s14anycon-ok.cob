      *>--- conformance-case
      *> id: s14anycon-ok
      *> rules: [2002-SR-14.8.4.2-10, 2014-SR-14.9.4.2-18,
      *>    SR-14.9.4.3-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14anycon:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYCON-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14ANYCONI-C" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYCONI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6).
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       MAIN.
           MOVE L TO W
           CALL "S14ANYCONL-C" AS NESTED USING BY CONTENT W
           DISPLAY W
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYCONL-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(6).
       PROCEDURE DIVISION USING M.
       MAIN.
           CONTINUE
           GOBACK.
       END PROGRAM S14ANYCONL-C.
       END PROGRAM S14ANYCONI-C.
       END PROGRAM S14ANYCON-C.
