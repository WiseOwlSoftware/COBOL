      *>--- conformance-case
      *> id: set-content-second-item-numeric-edited-control
      *> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of set-content-second-item-numeric-edited: both items
      *> are numeric, and each gets its largest value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCON2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(3) VALUE 1.
       01 N2 PIC 9(2) VALUE 1.
       01 NE PIC ZZ,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF N1 N2 TO FARTHEST-FROM-ZERO
           IF N1 = 999 AND N2 = 99 DISPLAY "FARTHEST" END-IF
           STOP RUN.
