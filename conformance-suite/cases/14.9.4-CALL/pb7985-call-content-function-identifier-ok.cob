      *>--- conformance-case
      *> id: pb7985-call-content-function-identifier-ok
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3,
      *>    1985-SR-X.5.2.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb7985-call-content-function-identifier:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985A-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB7985AS-C" USING BY CONTENT X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985AS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       SUB-PARA.
           DISPLAY L.
           EXIT PROGRAM.
       END PROGRAM PB7985AS-C.
       END PROGRAM PB7985A-C.
