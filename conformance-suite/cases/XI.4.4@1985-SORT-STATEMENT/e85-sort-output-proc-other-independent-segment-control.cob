      *>--- conformance-case
      *> id: e85-sort-output-proc-other-independent-segment-control
      *> rules: [1985-GR-XI.4.4.4-14]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR14b: "If a SORT statement appears in an
      *> independent segment, then any input procedures or output
      *> procedures referenced by that SORT statement must be
      *> contained" totally within non-independent segments, or "Wholly
      *> within the same independent segment as that SORT statement."
      *> The SORT is in the independent segment 60. Its output procedure
      *> is in segment 60 too. The control of
      *> e85-sort-output-proc-other-independent-segment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85OSC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "E85OSCW.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION 10.
       M1.
           GO TO S1.
       IN-1 SECTION 10.
       I1.
           MOVE "2" TO S-K.
           RELEASE S-R.
           MOVE "1" TO S-K.
           RELEASE S-R.
       SORTING SECTION 60.
       S1.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-1
<<             OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
<<     OUT-S SECTION 60.
       O1.
           RETURN SF AT END GO TO O2.
           DISPLAY S-K.
           GO TO O1.
       O2.
           EXIT.
