      *>--- conformance-case
      *> id: return-into-strong-group-of-another-type
      *> rules: [2002-SR-14.8.32.2-4, 2014-SR-14.9.32.2-3,
      *>    SR-14.9.34.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: return-into-strong-group-of-another-type-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.34.3 SR3 (§2002:14.8.32.2 SR4, §2014:14.9.32.2 SR3):
      *> "This record area shall be a strongly-typed group item of the
      *> same type as identifier-1."
      *> The record area is of the type T2 and W of the type T1. The two
      *> types have the same items, and are two types.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTSTRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RTSTRO.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR TYPE T2.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A1 PIC 9(4).
       01 T2 IS TYPEDEF STRONG.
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
