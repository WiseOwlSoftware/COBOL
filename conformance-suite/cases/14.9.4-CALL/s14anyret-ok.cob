      *>--- conformance-case
      *> id: s14anyret-ok
      *> rules: [2002-SR-14.8.4.2-10, 2014-SR-14.9.4.2-11,
      *>    SR-14.9.4.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14anyret:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYRET-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14ANYRETI-C" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYRETI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6).
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L.
       MAIN.
           MOVE L TO W
           CALL "S14ANYRETL-C" RETURNING W
           DISPLAY W
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ANYRETL-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(6).
       PROCEDURE DIVISION RETURNING M.
       MAIN.
           MOVE "ABCDEF" TO M
           GOBACK.
       END PROGRAM S14ANYRETL-C.
       END PROGRAM S14ANYRETI-C.
       END PROGRAM S14ANYRET-C.
