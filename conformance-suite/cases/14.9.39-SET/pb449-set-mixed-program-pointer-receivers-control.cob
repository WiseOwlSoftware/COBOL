      *>--- conformance-case
      *> id: pb449-set-mixed-program-pointer-receivers-control
      *> rules: [SR-14.9.39.3-21, 2014-SR-14.9.35.2-21,
      *>    2002-SR-14.8.35.2-20]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb449-set-mixed-program-pointer-receivers: each
      *> receiver is a program-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB449N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP1 USAGE PROGRAM-POINTER.
       01 PP2 USAGE PROGRAM-POINTER.
       01 PP3 USAGE PROGRAM-POINTER.
       01 WS-N PIC 9(4).
       01 WS-M PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PP3 PP1 TO PP2
           DISPLAY "DONE"
           STOP RUN.
