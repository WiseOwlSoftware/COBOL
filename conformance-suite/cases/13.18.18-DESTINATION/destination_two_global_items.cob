      *>--- conformance-case
      *> id: destination_two_global_items
      *> rules: [SR-13.18.18.3-3, 2014-SR-13.18.18.2-3,
      *>    2002-SR-13.16.17.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of destination-second-item-not-global: the same
      *> program with the violation removed (L-A is global too).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTGL2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-REC IS GLOBAL.
           05  G-A PIC X DESTINATION G-OK
<<             L-A.
       01  G-OK PIC X IS GLOBAL.
       01  L-A  PIC X IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
