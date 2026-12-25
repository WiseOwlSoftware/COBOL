      *>--- conformance-case
      *> id: s14anycon
      *> rules: [2002-SR-14.8.4.2-10, 2014-SR-14.9.4.2-18,
      *>    SR-14.9.4.3-18]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14anycon-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR18: identifier-4 is not described with ANY
      *> LENGTH. L on the marked line is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14ANYCONI" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYCONI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6).
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       MAIN.
           MOVE L TO W
<<         CALL "S14ANYCONL" AS NESTED USING BY CONTENT L
           DISPLAY W
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYCONL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(6).
       PROCEDURE DIVISION USING M.
       MAIN.
           CONTINUE
           GOBACK.
       END PROGRAM S14ANYCONL.
       END PROGRAM S14ANYCONI.
       END PROGRAM S14ANYCON.
