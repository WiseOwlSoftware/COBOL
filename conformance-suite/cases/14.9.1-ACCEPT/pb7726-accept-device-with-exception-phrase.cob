      *>--- conformance-case
      *> id: pb7726-accept-device-with-exception-phrase
      *> rules: [FMT-14.9.1.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A device ACCEPT prints no exception phrase (§1985:VI.6.5.2,
      *> §2002:14.8.1.1, §2014:14.9.1.1, §2023:14.9.1.2). (kb/Work
      *> PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT A ON EXCEPTION CONTINUE END-ACCEPT.
           STOP RUN.
