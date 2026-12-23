      *>--- conformance-case
      *> id: GR-8_5_2_1-p2-sub
      *> rules: [GR-8.5.2.1-p2]
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.1. A group subordinate to a strongly-typed group is strongly typed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N23STRONGSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 S.
             10 A PIC X(2).
             10 B PIC X(2).
       01 R TYPE T.
       PROCEDURE DIVISION.
           MOVE "1234" TO S OF R
           STOP RUN.
