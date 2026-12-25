      *>--- conformance-case
      *> id: search-second-when-next-sentence-end-search
      *> rules: [1985-SR-VI.6.22.3-5, SR-14.9.37.3-4, 2014-SR-14.9.34.2-2,
      *>    2002-SR-14.8.34.2-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: search-second-when-next-sentence-end-search-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR4 (§2014:14.9.34.2 SR2, §2002:14.8.34.2
      *> SR2): "If the END-SEARCH phrase is specified, the NEXT
      *> SENTENCE phrase shall not be specified." The first WHEN phrase
      *> of the marked SEARCH statement has an imperative statement,
      *> the second one NEXT SENTENCE. Fails if only the first WHEN
      *> phrase is examined.
      *> §1985:VI.6.22.3 SR5 says the same.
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
<<         SEARCH E WHEN A(I) GO TO X WHEN B(I) NEXT SENTENCE END-SEARCH
           DISPLAY "TAIL".
           STOP RUN.
       X.
           DISPLAY "FIRST WHEN".
           STOP RUN.
