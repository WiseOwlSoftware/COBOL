      *>--- conformance-case
      *> id: sort-in-independent-segment-input-proc-partly-85-control
      *> rules: [1985-GR-XI.4.4.4-14]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of sort-in-independent-segment-input-proc-partly-85:
      *> the SORT and all the sections of its input and output procedures
      *> are in the independent segment 60 (§1985:XI.4.4.4 GR14b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21IC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "M21ICW.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION 60.
       M1.
           SORT SF ON ASCENDING KEY S-K
<<             INPUT PROCEDURE IS IN-1 THRU IN-2
               OUTPUT PROCEDURE IS OUT-1.
           STOP RUN.
<<     IN-1 SECTION 60.
       I1.
           MOVE "2" TO S-K.
           RELEASE S-R.
       IN-2 SECTION 60.
       I2.
           MOVE "1" TO S-K.
           RELEASE S-R.
       OUT-1 SECTION 60.
       O1.
           RETURN SF AT END DISPLAY "NONE".
           DISPLAY "FIRST " S-K.
           RETURN SF AT END DISPLAY "NONE".
           DISPLAY "SECOND " S-K.
