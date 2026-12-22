      *>--- conformance-case
      *> id: pb7726-accept-variable-length-group
      *> rules: [SR-14.9.1.3-6, 2014-SR-14.9.1.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ACCEPT does not receive into a variable-length group
      *> (§2014:14.9.1.2 SR6, §2023:14.9.1.3 SR6). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X DYNAMIC LENGTH LIMIT 4.
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT G.
           STOP RUN.
