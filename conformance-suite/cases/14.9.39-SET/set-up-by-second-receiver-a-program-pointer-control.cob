      *>--- conformance-case
      *> id: set-up-by-second-receiver-a-program-pointer-control
      *> rules: [SR-14.9.39.3-23, 2014-SR-14.9.35.2-23,
      *>    2002-SR-14.8.35.2-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-up-by-second-receiver-a-program-pointer: both
      *> items are data-pointers, and both go from A to B of the item
      *> D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUP2P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 D PIC X(4) VALUE "ABCD".
       01 L1 PIC X BASED.
       01 L2 PIC X BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P1 P2 TO ADDRESS OF D
           SET P1 P2 UP BY 1
           SET ADDRESS OF L1 TO P1
           SET ADDRESS OF L2 TO P2
           DISPLAY L1 L2
           STOP RUN.
