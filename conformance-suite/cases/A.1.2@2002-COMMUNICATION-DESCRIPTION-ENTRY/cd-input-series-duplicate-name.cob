      *>--- conformance-case
      *> id: cd-input-series-duplicate-name
      *> rules: [2002-SR-A.1.2.2-6, 1985-SR-XIV.2.2.3-6]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-entry-refusal-control-series
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR6: "Data-name-1, data-name-2, data-name-3,
      *> data-name-4, data-name-5, data-name-6, data-name-7,
      *> data-name-8, data-name-9, data-name-10, and data-name-11 shall
      *> be unique within the CD entry." The entry has the series of
      *> data-names in place of the clauses. The marked line breaks the
      *> rule: the eleventh name is the first one again. Fails if only
      *> the names of the clauses are compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4A6S.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           A1 A2 A3 A4 A5
           A6 A7 A8 A9 A10
<<         A1.
       CD CIO FOR I-O
           B1 B2 B3 B4 B5
           B6.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
