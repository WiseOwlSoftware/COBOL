      *>--- conformance-case
      *> id: search-all-second-sending-operand-is-key
      *> rules: [SR-14.9.37.3-10, 2014-SR-14.9.34.2-8,
      *>    2002-SR-14.8.34.2-8, 1985-SR-VI.6.22.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: search-all-two-conditions-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR10 (§2014:14.9.34.2 SR8, §2002:14.8.34.2 SR8):
      *> identifier-4 and the identifiers of both arithmetic expressions
      *> "shall be neither referenced in the KEY phrase of the OCCURS
      *> clause associated with identifier-1 nor subscripted by the first
      *> index-name associated with identifier-1". Identifier-4, the
      *> operand of the condition after AND, is the key K3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLID4.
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
<<         SEARCH ALL E WHEN K1 (IX) = V (1) + 1
                   AND K2 (IX) = K3 (1)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
