      *>--- conformance-case
      *> id: search-all-second-condition-name-literal-subscript
      *> rules: [SR-14.9.37.3-9, 2014-SR-14.9.34.2-7,
      *>    2002-SR-14.8.34.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: search-all-two-condition-names-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR9 (§2014:14.9.34.2 SR7, §2002:14.8.34.2 SR7):
      *> "All referenced condition-names" shall be "subscripted by the
      *> first index-name associated with identifier-1". The first one
      *> is; the second has a literal for its subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLCSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K1 K2
               INDEXED BY IX.
             10 K1 PIC 9.
                88 C1 VALUE 1.
             10 K2 PIC 9.
                88 C2 VALUE 2.
             10 K3 PIC 9.
                88 C3 VALUE 3.
             10 V  PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123045607890" TO T
<<         SEARCH ALL E WHEN C1 (IX) AND C2 (2)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
