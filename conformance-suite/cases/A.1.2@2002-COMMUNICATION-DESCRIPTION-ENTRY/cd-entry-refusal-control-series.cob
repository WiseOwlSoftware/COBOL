      *>--- conformance-case
      *> id: cd-entry-refusal-control-series
      *> rules: [2002-SR-A.1.2.2-6, 2002-SR-A.1.2.2-15,
      *>     1985-SR-XIV.2.2.3-6, 1985-SR-XIV.2.2.3-15]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused series of data-names of
      *> §2002:A.1.2.2 SR6 and SR15: the second option of an input and
      *> of an input-output CD entry, each with names that are all
      *> different.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDOKS.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           A1 A2 A3 A4 A5
           A6 A7 A8 A9 A10
           A11.
       CD CIO FOR I-O
           B1 B2 B3 B4 B5
           B6.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
