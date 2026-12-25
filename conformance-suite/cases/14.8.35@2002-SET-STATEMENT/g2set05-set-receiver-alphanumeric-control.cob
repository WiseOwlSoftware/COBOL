      *>--- conformance-case
      *> id: g2set05-set-receiver-alphanumeric-control
      *> rules: [1985-SR-VI.6.23.3-2, SR-14.9.39.3-1, 2014-SR-14.9.35.2-1,
      *>    2002-SR-14.8.35.2-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of g2set05-set-receiver-alphanumeric: W-FR is an
      *> integer data item and becomes 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SET05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC X OCCURS 5 INDEXED BY IX.
       01  W-FR  PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3
           SET W-FR TO IX
           IF W-FR = "003" DISPLAY "THREE" END-IF
           STOP RUN.
