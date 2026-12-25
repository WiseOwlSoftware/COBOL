      *>--- conformance-case
      *> id: pb6007-merge-output-reach-out-and-back-85
      *> rules: [1985-SR-XVI.3.3.3-p1, 1985-SR-XVI.3.3.3-1]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb6007-merge-output-reach-out-and-back-85-control
      *>---
      *> §1985:XVI.3.3.3: "If the MERGE statement appears in a section
      *> that is not in an independent segment, then any output
      *> procedure referenced by that MERGE statement must appear"
      *> The output procedure named is O30 (segment 30) and O70 (segment
      *> 70). O30-1 goes out to O20-1, which comes back to O30-X, and
      *> O30-X falls into O70: both segments hold it. In the control O70
      *> has segment 40.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGMG5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SEGMG51.DAT".
           SELECT F2 ASSIGN TO "SEGMG52.DAT".
           SELECT M ASSIGN TO "SEGMG5W.DAT".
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
       O20 SECTION 20.
       O20-1.
           DISPLAY "O20".
           GO TO O30-X.
       MERGE-SEC SECTION 10.
       MERGE-1.
           MERGE M ON ASCENDING KEY K USING F1 F2
<<             OUTPUT PROCEDURE IS O30 THRU O70.
           STOP RUN.
       O30 SECTION 30.
       O30-1.
           GO TO O20-1.
       O30-X.
           DISPLAY "O30-X".
       O70 SECTION 70.
       O70-1.
           RETURN M AT END GO TO O70-X.
           DISPLAY T.
           GO TO O70-1.
       O70-X.
           EXIT.
