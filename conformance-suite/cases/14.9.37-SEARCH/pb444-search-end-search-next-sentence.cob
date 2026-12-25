      *>--- conformance-case
      *> id: pb444-search-end-search-next-sentence
      *> rules: [SR-14.9.37.3-4, 2014-SR-14.9.34.2-2,
      *>    2002-SR-14.8.34.2-2, 1985-SR-VI.6.22.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb444-search-end-search-next-sentence-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR4. The marked SEARCH statement has the NEXT
      *> SENTENCE phrase and the END-SEARCH phrase.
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
              WHEN K (IX) = 03 NEXT SENTENCE
           END-SEARCH
           DISPLAY "TAIL".
           STOP RUN.
