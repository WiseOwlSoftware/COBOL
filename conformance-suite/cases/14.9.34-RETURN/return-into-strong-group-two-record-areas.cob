      *>--- conformance-case
      *> id: return-into-strong-group-two-record-areas
      *> rules: [2002-SR-14.8.32.2-4, 2014-SR-14.9.32.2-3,
      *>    SR-14.9.34.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: return-into-strong-group-of-another-type-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.34.3 SR3 (§2002:14.8.32.2 SR4, §2014:14.9.32.2 SR3):
      *> "If identifier-1 is a strongly-typed group item, there shall be
      *> exactly one record area subordinate to the SD for file-name-1."
      *> SW has two record areas, and each is of the type of W. Fails if
      *> the compiler compares the types and does not count the record
      *> areas. No program breaks this half of the rule alone: the second
      *> area redefines a strongly-typed item (§2023:13.18.57.3 SR4),
      *> and with two record descriptions SR2 b) asks for an alphanumeric
      *> group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTSTR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTSTR2.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR TYPE T1.
       01  SR2 TYPE T1.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A1 PIC 9(4).
       01 W TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ASCENDING KEY A1 OF SR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           DISPLAY "DONE"
           STOP RUN.
       FEED.
           CONTINUE.
       DRAIN.
<<         RETURN SW INTO W AT END CONTINUE END-RETURN.
