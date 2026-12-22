      *>--- conformance-case
      *> id: pb7880-usage-byte-order-under-group
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7880 - ISO 2023:13.18.60.3 SR2 (2014:13.18.60.2 SR2,
      *> 2002:13.16.58.2 SR2): a USAGE clause of a group may be written
      *> again for a subordinate, "but the same usage shall be specified
      *> in both entries".
      *> The endianness-phrase is part of the usage specification
      *> (2023:14.9.25.4 GR6 c): usage specifications that differ "only in
      *> endianness specifications"); A's is not its group's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7880EN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
           05  A USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
