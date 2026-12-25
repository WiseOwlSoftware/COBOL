      *>--- conformance-case
      *> id: pb444-search-all-end-search-next-sentence
      *> rules: [SR-14.9.37.3-4, 2014-SR-14.9.34.2-2,
      *>    2002-SR-14.8.34.2-2, 1985-SR-VI.6.22.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb444-search-all-end-search-next-sentence-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR4 (ALL FORMATS): "If the END-SEARCH phrase
      *> is specified, the NEXT SENTENCE phrase shall not be
      *> specified." The marked statement is of format 2 and has both
      *> phrases. Fails if only format 1 is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB444ESNS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "0102030405" TO T.
<<         SEARCH ALL E WHEN K (IX) = 03 NEXT SENTENCE END-SEARCH
           DISPLAY "TAIL".
           STOP RUN.
