      *>--- conformance-case
      *> id: merge-using-and-giving-file-on-one-reel
      *> rules: [1985-SR-XI.4.1.3-6]
      *> requires: [multiple-file-tape-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: merge-multiple-file-reel-control
      *>---
      *> §1985:XI.4.1.3 SR6: "No two files specified in any one MERGE
      *> statement may reside on the same multiple file reel."
      *> A USING file, F2, and the GIVING file are on one reel. A
      *> compiler that compares the USING files alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGREELG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGREEL.srt".
           SELECT F1 ASSIGN TO "MRGREEL1.dat".
           SELECT F2 ASSIGN TO "MRGREEL2.dat".
           SELECT FG ASSIGN TO "MRGREELg.dat".
           SELECT FX ASSIGN TO "MRGREELx.dat".
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS F2 FG.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01 SR.
          05 SK PIC 99.
          05 SV PIC X(4).
       FD  F1.
       01 R1 PIC X(6).
       FD  F2.
       01 R2 PIC X(6).
       FD  FG.
       01 RG PIC X(6).
       FD  FX.
       01 RX PIC X(6).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN OUTPUT F2.
           CLOSE F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
