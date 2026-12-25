      *>--- conformance-case
      *> id: search-all-second-condition-name-two-values
      *> rules: [SR-14.9.37.3-9, 2014-SR-14.9.34.2-7,
      *>    2002-SR-14.8.34.2-7, 1985-SR-VI.6.22.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: search-all-two-condition-names-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR9: "All referenced condition-names shall be
      *> defined as having only a single value". The first
      *> condition-name has one value; C2, after AND, has two. Fails if
      *> only the first condition-name is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLCTWO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K1 K2
               INDEXED BY IX.
             10 K1 PIC 9.
                88 C1 VALUE 1.
             10 K2 PIC 9.
                88 C2 VALUE 2 5.
             10 K3 PIC 9.
                88 C3 VALUE 3.
             10 V  PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123045607890" TO T
<<         SEARCH ALL E WHEN C1 (IX) AND C2 (IX)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
