      *>--- conformance-case
      *> id: pb444-search-end-search-next-sentence-control
      *> rules: [SR-14.9.37.3-4, 2014-SR-14.9.34.2-2,
      *>    2002-SR-14.8.34.2-2, 1985-SR-VI.6.22.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb444-search-end-search-next-sentence: a period ends
      *> the statement and it has no END-SEARCH phrase. NEXT SENTENCE is
      *> an archaic element from 2002, so both programs mark it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB444ESNS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
<<         SEARCH E AT END CONTINUE
              WHEN K (IX) = 03 NEXT SENTENCE.
           DISPLAY "TAIL".
           STOP RUN.
