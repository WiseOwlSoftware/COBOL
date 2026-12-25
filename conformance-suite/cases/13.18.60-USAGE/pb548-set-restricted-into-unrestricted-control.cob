      *>--- conformance-case
      *> id: pb548-set-restricted-into-unrestricted-control
      *> rules: [GR-13.18.60.4-23, SR-14.9.39.3-19,
      *>    2014-SR-14.9.35.2-19, 2002-SR-14.8.35.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb548-set-restricted-into-unrestricted: identifier-5
      *> is restricted to the same type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB548NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT IS TYPEDEF STRONG.
          05 F1 PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO TT.
       01 V TYPE TT.
       01 P TYPE PT.
       01 R TYPE PT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF V
           SET R TO P
           DISPLAY "DONE"
           STOP RUN.
