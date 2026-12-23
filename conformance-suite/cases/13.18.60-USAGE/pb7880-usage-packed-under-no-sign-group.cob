      *>--- conformance-case
      *> id: pb7880-usage-packed-under-no-sign-group
      *> rules: [SR-13.18.60.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7880 - ISO 2023:13.18.60.3 SR2 (2014:13.18.60.2 SR2,
      *> 2002:13.16.58.2 SR2): a USAGE clause of a group may be written
      *> again for a subordinate, "but the same usage shall be specified
      *> in both entries".
      *> WITH NO SIGN "reserves no storage for representing any sign value"
      *> (2023:13.18.60.4 GR11) and the clause without it represents one:
      *> two manners of representation (GR2), so two usages.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7880PN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE PACKED-DECIMAL WITH NO SIGN.
           05  H USAGE PACKED-DECIMAL.
               10  A PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
