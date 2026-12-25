      *>--- conformance-case
      *> id: pb128-call-constant-by-reference-ok
      *> rules: [SR-14.9.4.3-5, 2014-SR-14.9.4.2-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of pb128-call-constant-by-reference: the same
      *> program with the violation removed. By content the item is a
      *> sending operand, and the called program changes a copy.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128CG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB128CS" USING BY CONTENT KA
           DISPLAY KA
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       S-P.
           MOVE "BBBB" TO L
           GOBACK.
       END PROGRAM PB128CS.
       END PROGRAM PB128CG.
