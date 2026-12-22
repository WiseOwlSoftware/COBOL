      *>--- conformance-case
      *> id: pb7880-usage-default-sign-under-unsigned-group
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2,
      *>     2002-SR-13.16.58.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7880 - ISO 2023:13.18.60.3 SR2 (2014:13.18.60.2 SR2,
      *> 2002:13.16.58.2 SR2): a USAGE clause of a group may be written
      *> again for a subordinate, "but the same usage shall be specified
      *> in both entries".
      *> A writes neither SIGNED nor UNSIGNED, so it specifies SIGNED, the
      *> default (2023:5.2.6.3); its group specifies UNSIGNED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7880DS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE BINARY-LONG UNSIGNED.
           05  G1.
               10  A USAGE BINARY-LONG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
