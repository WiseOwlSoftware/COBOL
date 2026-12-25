      *>--- conformance-case
      *> id: string-into-group-inside-strong-group
      *> rules: [SR-14.9.43.3-6, 2014-SR-14.9.39.2-6,
      *>    2002-SR-14.8.39.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: string-into-group-inside-strong-group-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR6 (§2014:14.9.39.2 SR6, §2002:14.8.39.2 SR5):
      *> "Identifier-3 shall not reference a strongly-typed group item."
      *> SG has no TYPE clause; it is a group item subordinate to one
      *> that is strongly typed, and so strongly typed itself. Fails if
      *> only a group with its own TYPE clause is known as strongly
      *> typed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRSGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 SG.
             10 SA PIC X(4).
       01 ST TYPE ST-T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO SA OF ST
<<         STRING "AB" DELIMITED BY SIZE INTO SG OF ST
           DISPLAY SA OF ST
           STOP RUN.
