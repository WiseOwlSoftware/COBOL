      *>--- conformance-case
      *> id: search-second-when-next-sentence-end-search-control
      *> rules: [1985-SR-VI.6.22.3-5, SR-14.9.37.3-4, 2014-SR-14.9.34.2-2,
      *>    2002-SR-14.8.34.2-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of search-second-when-next-sentence-end-search: a
      *> period ends the statement and it has no END-SEARCH phrase. K
      *> (1) is 3, so the second WHEN phrase passes control to the next
      *> sentence. NEXT SENTENCE is an archaic element from 2002, so
      *> both programs mark it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRNSES2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 INDEXED BY I.
              10 K PIC 9.
                 88 A VALUE 1.
                 88 B VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "32222" TO T.
           SET I TO 1.
<<         SEARCH E WHEN A(I) GO TO X WHEN B(I) NEXT SENTENCE.
           DISPLAY "TAIL".
           STOP RUN.
       X.
           DISPLAY "FIRST WHEN".
           STOP RUN.
