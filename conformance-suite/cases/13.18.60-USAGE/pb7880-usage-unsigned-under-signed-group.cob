      *>--- conformance-case
      *> id: pb7880-usage-unsigned-under-signed-group
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2,
      *>     2002-SR-13.16.58.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7880 - ISO 2023:13.18.60.3 SR2 (2014:13.18.60.2 SR2,
      *> 2002:13.16.58.2 SR2): a USAGE clause of a group may be written
      *> again for a subordinate, "but the same usage shall be specified
      *> in both entries".
      *> A specifies BINARY-CHAR UNSIGNED and its group BINARY-CHAR SIGNED:
      *> two usages, each with its own range (2023:13.18.60.4 GR12).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7880US.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE BINARY-CHAR SIGNED.
           05  A USAGE BINARY-CHAR UNSIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
