      *>--- conformance-case
      *> id: cd-io-initial-clause-out-of-place-control
      *> rules: [2002-SR-A.1.2.2-3, 1985-SR-XIV.2.2.3-3]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of cd-io-initial-clause-out-of-place: the same
      *> program without the violation (§2002:A.1.2.2 SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINITR.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CIO FOR INITIAL I-O
           STATUS KEY IS K.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
