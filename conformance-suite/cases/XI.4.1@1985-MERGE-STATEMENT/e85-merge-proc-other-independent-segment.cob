      *>--- conformance-case
      *> id: e85-merge-proc-other-independent-segment
      *> rules: [1985-GR-XI.4.1.4-13, 1985-SR-XVI.3.3.3-L2.2,
      *>    1985-SR-XVI.3.3.3-p2]
      *> flag: {kind: syntax, at: [85], why: "the segment-numbers are in the section headers", conflict: "the procedures the MERGE statement names and the segment-number of a section they are in"}
      *> control: e85-merge-proc-other-independent-segment-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR13b: "If a MERGE statement appears in an
      *> independent segment, then any output procedure referenced by
      *> that MERGE statement must be contained" totally within
      *> non-independent segments, or "Wholly within the same
      *> independent segment as that MERGE statement." The MERGE is in
      *> the independent segment 60. Its output procedure is in the
      *> independent segment 61. The two lines marked << disagree; in
      *> the control e85-merge-proc-other-independent-segment-control,
      *> which marks the same places, they agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85DGF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85DGFA.DAT".
           SELECT F2 ASSIGN TO "E85DGFB.DAT".
           SELECT SF ASSIGN TO "E85DGFW.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION 10.
       M1.
           OPEN OUTPUT F1 F2.
           MOVE "2" TO R1.
           WRITE R1.
           MOVE "1" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           GO TO S1.
       MERGING SECTION 60.
       S1.
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
<<             OUTPUT PROCEDURE IS OUT-1.
           STOP RUN.
<<     OUT-1 SECTION 61.
       O1.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "FIRST " S-K.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "SECOND " S-K.
