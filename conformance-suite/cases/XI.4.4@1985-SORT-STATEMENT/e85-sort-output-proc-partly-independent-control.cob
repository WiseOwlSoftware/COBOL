      *>--- conformance-case
      *> id: e85-sort-output-proc-partly-independent-control
      *> rules: [1985-GR-XI.4.4.4-14]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR14a: "If a SORT statement appears in a
      *> section that is not in an independent segment, then any input
      *> procedures or output procedures referenced by that SORT
      *> statement must appear" totally within non-independent
      *> segments, or "Wholly contained in a single independent
      *> segment." The SORT and its input procedure are in segment 10.
      *> Its output procedure is OUT-1, in segment 10, THRU OUT-2, also
      *> in segment 10. The control of
      *> e85-sort-output-proc-partly-independent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85OPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "E85OPCW.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION 10.
       M1.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-1
<<             OUTPUT PROCEDURE IS OUT-1 THRU OUT-2.
           STOP RUN.
       IN-1 SECTION 10.
       I1.
           MOVE "2" TO S-K.
           RELEASE S-R.
           MOVE "1" TO S-K.
           RELEASE S-R.
       OUT-1 SECTION 10.
       O1.
           RETURN SF AT END DISPLAY "NONE".
           DISPLAY "OUT-1 " S-K.
<<     OUT-2 SECTION 10.
       O2.
           RETURN SF AT END DISPLAY "NONE".
           DISPLAY "OUT-2 " S-K.
