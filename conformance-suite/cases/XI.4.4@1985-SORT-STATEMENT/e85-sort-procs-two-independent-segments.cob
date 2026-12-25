      *>--- conformance-case
      *> id: e85-sort-procs-two-independent-segments
      *> rules: [1985-GR-XI.4.4.4-14, 1985-SR-XVI.3.3.4-2]
      *> flag: {kind: syntax, at: [85], why: "the segment-numbers are in the section headers", conflict: "the procedures the SORT statement names and the segment-number of a section they are in"}
      *> control: e85-sort-procs-two-independent-segments-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR14a: "If a SORT statement appears in a
      *> section that is not in an independent segment, then any input
      *> procedures or output procedures referenced by that SORT
      *> statement must appear" totally within non-independent
      *> segments, or "Wholly contained in a single independent
      *> segment." The SORT is in segment 10 and its input procedure is
      *> IN-1 THRU IN-2. IN-1 is in the independent segment 60 and IN-2
      *> in 61. The two lines marked << disagree; in the control
      *> e85-sort-procs-two-independent-segments-control, which marks
      *> the same places, they agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85DDF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "E85DDFW.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION 10.
       M1.
           SORT SF ON ASCENDING KEY S-K
<<             INPUT PROCEDURE IS IN-1 THRU IN-2
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       OUT-S SECTION 10.
       O1.
           RETURN SF AT END GO TO O2.
           DISPLAY S-K.
           GO TO O1.
       O2.
           EXIT.
       IN-1 SECTION 60.
       I1.
           MOVE "2" TO S-K.
           RELEASE S-R.
<<     IN-2 SECTION 61.
       I2.
           MOVE "1" TO S-K.
           RELEASE S-R.
