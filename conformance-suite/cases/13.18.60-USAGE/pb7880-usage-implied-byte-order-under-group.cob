      *>--- conformance-case
      *> id: pb7880-usage-implied-byte-order-under-group
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7880 - ISO 2023:13.18.60.3 SR2 (2014:13.18.60.2 SR2,
      *> 2002:13.16.58.2 SR2): a USAGE clause of a group may be written
      *> again for a subordinate, "but the same usage shall be specified
      *> in both entries".
      *> A writes no endianness-phrase, so the FLOAT-BINARY clause implies
      *> HIGH-ORDER-RIGHT for it (2023:13.18.60.4 GR19 c)); its group writes
      *> HIGH-ORDER-LEFT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7880EI.
       OPTIONS.
           FLOAT-BINARY DEFAULT IS HIGH-ORDER-RIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
           05  A USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
