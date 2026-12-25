      *>--- conformance-case
      *> id: set-content-later-item-numeric-edited-control
      *> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of set-content-later-item-numeric-edited: the second
      *> item is numeric too, and both hold their greatest value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 999.
       01  E PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF A E TO FARTHEST-FROM-ZERO
           IF A = 999 AND E = 999
               DISPLAY "BOTH SET"
           END-IF
           STOP RUN.
