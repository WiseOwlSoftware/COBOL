      *>--- conformance-case
      *> id: pb548-set-unrestricted-into-restricted-control
      *> rules: [GR-13.18.60.4-23, SR-14.9.39.3-19,
      *>    2014-SR-14.9.35.2-19, 2014-GR-13.18.60.3-22,
      *>    2002-SR-14.8.35.2-19, 2002-GR-13.16.58.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb548-set-unrestricted-into-restricted: identifier-6
      *> is restricted to the type of identifier-5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB548NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT IS TYPEDEF STRONG.
          05 F1 PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO TT.
       01 P TYPE PT.
       01 R TYPE PT.
       01 V TYPE TT.
       01 C PIC X(8) VALUE "12345678".
       01 L TYPE TT BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO F1 OF V
           SET R TO ADDRESS OF V
           SET P TO R
           SET ADDRESS OF L TO P
           DISPLAY "L=[" F1 OF L "]"
           STOP RUN.
