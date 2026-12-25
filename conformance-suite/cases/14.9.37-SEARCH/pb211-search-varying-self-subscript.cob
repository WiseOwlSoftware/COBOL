      *>--- conformance-case
      *> id: pb211-search-varying-self-subscript
      *> rules: [SR-14.9.37.3-5, 2014-SR-14.9.34.2-3,
      *>    2002-SR-14.8.34.2-3, 1985-SR-VI.6.22.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb211-search-varying-self-subscript-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.37.3 SR5, second sentence: identifier-2 "shall not be
      *> subscripted by the first or only index-name specified in the INDEXED
      *> phrase" of identifier-1. K (IX) moves with every step of the scan.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB211N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "222" TO T
           SET IX TO 1.
<<         SEARCH E VARYING K (IX) AT END DISPLAY "NONE"
               WHEN K (IX) = 2 DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
