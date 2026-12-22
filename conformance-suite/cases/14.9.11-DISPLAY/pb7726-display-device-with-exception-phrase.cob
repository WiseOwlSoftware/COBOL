      *>--- conformance-case
      *> id: pb7726-display-device-with-exception-phrase
      *> rules: [FMT-14.9.11.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A device DISPLAY prints no exception phrase (§1985:VI.6.10.2,
      *> §2002:14.8.10.1, §2014:14.9.10.1, §2023:14.9.11.2). (kb/Work
      *> PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A ON EXCEPTION CONTINUE END-DISPLAY.
           STOP RUN.
