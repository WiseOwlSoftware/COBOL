      *>--- conformance-case
      *> id: pb155-set-to-edited-control
      *> rules: [SR-14.9.39.3-2, 2014-SR-14.9.35.2-2,
      *>    2002-SR-14.8.35.2-2, 1985-SR-VI.6.23.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb155-set-to-edited: identifier-2 is a data item of
      *> class index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC XXBXX VALUE "AB CD".
       01 XD USAGE INDEX.
       01 T.
          05 E OCCURS 3 INDEXED BY IX PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 1
           SET XD TO IX
           SET IX TO XD
           DISPLAY "DONE"
           STOP RUN.
