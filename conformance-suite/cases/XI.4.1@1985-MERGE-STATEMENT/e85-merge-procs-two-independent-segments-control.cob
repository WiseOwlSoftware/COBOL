      *>--- conformance-case
      *> id: e85-merge-procs-two-independent-segments-control
      *> rules: [1985-GR-XI.4.1.4-13]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR13a: "If the MERGE statement appears in a
      *> section that is not in an independent segment, then any output
      *> procedure referenced by that MERGE statement must appear"
      *> totally within non-independent segments, or "Wholly contained
      *> in a single independent segment." The MERGE is in segment 10
      *> and its output procedure is OUT-1 THRU OUT-2. OUT-1 and OUT-2
      *> are in the independent segment 60. The control of
      *> e85-merge-procs-two-independent-segments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85DFC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85DFCA.DAT".
           SELECT F2 ASSIGN TO "E85DFCB.DAT".
           SELECT SF ASSIGN TO "E85DFCW.DAT".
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
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
<<             OUTPUT PROCEDURE IS OUT-1 THRU OUT-2.
           STOP RUN.
       OUT-1 SECTION 60.
       O1.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "OUT-1 " S-K.
<<     OUT-2 SECTION 60.
       O2.
           RETURN SF AT END DISPLAY "EARLY END".
           DISPLAY "OUT-2 " S-K.
