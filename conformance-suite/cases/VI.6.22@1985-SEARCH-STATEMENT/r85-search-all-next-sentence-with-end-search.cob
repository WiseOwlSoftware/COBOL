      *>--- conformance-case
      *> id: r85-search-all-next-sentence-with-end-search
      *> rules: [1985-SR-VI.6.22.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.22.3 SR5: "If the END-SEARCH phrase is specified,
      *> the NEXT SENTENCE phrase must not be specified."
      *> The SEARCH ALL statement has both phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C51.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 ASCENDING KEY K INDEXED BY IX.
               10  K PIC 9.
       PROCEDURE DIVISION.
       M.
           SEARCH ALL E AT END DISPLAY "N"
               WHEN K (IX) = 2 NEXT SENTENCE
           END-SEARCH.
           STOP RUN.
