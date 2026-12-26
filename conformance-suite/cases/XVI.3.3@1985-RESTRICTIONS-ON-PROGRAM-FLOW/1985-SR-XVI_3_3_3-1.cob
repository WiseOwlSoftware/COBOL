      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_3-1
      *> rules: [1985-SR-XVI.3.3.3-p1, 1985-SR-XVI.3.3.3-1,
      *>    1985-GR-XI.4.1.4-13, 1985-SR-XVI.3.3.3-2]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the segment-numbers are in
      *>    the section headers"}
      *> control: 1985-SR-XVI_3_3_3-1-control
      *>---
      *> §1985:XVI.3.3.3: "If the MERGE statement appears in a section
      *> that is not in an independent segment, then any output
      *> procedure referenced by that MERGE statement must appear"
      *> The MERGE statement is in segment 10; its output procedure lies
      *> in OA of segment 20 and OB of segment 60, in the control of
      *> segment 30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGMG1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SEGMG11.DAT".
           SELECT F2 ASSIGN TO "SEGMG12.DAT".
           SELECT M ASSIGN TO "SEGMG1W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(2).
       FD  F2.
       01  R2 PIC X(2).
       SD  M.
       01  MR.
           05  K PIC 9.
           05  T PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           OPEN OUTPUT F1 F2.
           MOVE "1A" TO R1.
           WRITE R1.
           MOVE "3C" TO R1.
           WRITE R1.
           MOVE "2B" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           GO TO MERGE-1.
       MERGE-SEC SECTION 10.
       MERGE-1.
           MERGE M ON ASCENDING KEY K USING F1 F2
<<             OUTPUT PROCEDURE IS OA THRU OB.
           STOP RUN.
       OA SECTION 20.
       OA-1.
           RETURN M AT END GO TO OB-1.
           DISPLAY T.
           GO TO OA-1.
       OB SECTION 60.
       OB-1.
           DISPLAY "END".
