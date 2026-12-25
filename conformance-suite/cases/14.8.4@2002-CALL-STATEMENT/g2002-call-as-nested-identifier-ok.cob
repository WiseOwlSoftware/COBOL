      *>--- conformance-case
      *> id: g2002-call-as-nested-identifier-ok
      *> rules: [2002-SR-14.8.4.2-13, 2014-SR-14.9.4.2-15,
      *>    SR-14.9.4.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-call-as-nested-identifier:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL04-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(8) VALUE "G2CAL04I".
       PROCEDURE DIVISION.
       MAIN.
           CALL "G2CAL04I-C" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAL04I-C.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IN"
           GOBACK.
       END PROGRAM G2CAL04I-C.
       END PROGRAM G2CAL04-C.
