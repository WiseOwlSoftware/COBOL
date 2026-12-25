      *>--- conformance-case
      *> id: search-all-middle-condition-name-left-out
      *> rules: [SR-14.9.37.3-11, 2014-SR-14.9.34.2-9,
      *>    2002-SR-14.8.34.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: search-all-three-condition-names-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR11 (§2014:14.9.34.2 SR9, §2002:14.8.34.2 SR9):
      *> when a key is referenced, "all preceding data-names in that KEY
      *> phrase or their associated condition-names shall also be
      *> referenced". Condition-names of K1 and K3 are, and none of K2
      *> is, nor K2 itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLMIDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K1 K2 K3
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
<<         SEARCH ALL E WHEN C1 (IX) AND C3 (IX)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
