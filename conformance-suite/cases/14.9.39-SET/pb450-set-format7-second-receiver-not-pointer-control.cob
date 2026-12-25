      *>--- conformance-case
      *> id: pb450-set-format7-second-receiver-not-pointer-control
      *> rules: [SR-14.9.39.3-17, GR-14.9.39.4-12, FMT-14.9.39.2,
      *>    2014-SR-14.9.35.2-17, 2002-SR-14.8.35.2-17,
      *>    2002-GR-14.8.35.3-11, 2014-GR-14.9.35.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb450-set-format7-second-receiver-not-pointer: each
      *> receiver is a data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB450SR17.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A PIC X(4) VALUE "AAAA".
       01 WS-N PIC 9(4) VALUE 7.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 B1 BASED.
          05 B1A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET P1 TO ADDRESS OF REC-A.
           SET ADDRESS OF B1 P2 TO P1.
           DISPLAY B1A.
           STOP RUN.
