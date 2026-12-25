      *>--- conformance-case
      *> id: pb450-set-format7-restricted-sender-second-receiver-control
      *> rules: [SR-14.9.39.3-19, 2014-SR-14.9.35.2-19,
      *>    2002-SR-14.8.35.2-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of
      *> pb450-set-format7-restricted-sender-second-receiver: the
      *> second receiver is restricted to the type TT too. B1 shows the
      *> content of R-INST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB450R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-A PIC X(4).
       01 PTR-T TYPEDEF USAGE POINTER TO TT.
       01 R-INST TYPE TT.
       01 P-R TYPE PTR-T.
       01 P2 TYPE PTR-T.
       01 B1 BASED TYPE TT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO TT-A OF R-INST
           SET P-R TO ADDRESS OF R-INST
           SET ADDRESS OF B1 P2 TO P-R
           DISPLAY TT-A OF B1
           STOP RUN.
