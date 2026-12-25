      *>--- conformance-case
      *> id: sort-merge-output-procedures-in-independent-segments-85
      *> rules: [1985-GR-XVI.1.4.3-2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.1.4.3: "On subsequent transfers of control to the
      *> segment, an independent segment is also in its initial state
      *> when"
      *> §1985:XVI.1.4.3 GR2: "Control is transferred to that segment as
      *> the result of the implicit transfer of control between a SORT
      *> or MERGE statement, in a segment with a different
      *> segment-number, and an associated input or output procedure in
      *> that independent segment."
      *> The output procedure of the SORT statement lies in segment 60,
      *> that of the MERGE statement in segment 70, both statements in
      *> segment 0, and each statement is executed twice. Each output
      *> procedure begins with a GO TO that it alters, so a second
      *> execution in the last-used state would show LATER. The segment
      *> is in its initial state each time: FIRST every time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGOUTP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SEGOUTP1.DAT".
           SELECT F2 ASSIGN TO "SEGOUTP2.DAT".
           SELECT SF ASSIGN TO "SEGOUTPS.DAT".
           SELECT MF ASSIGN TO "SEGOUTPM.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(2).
       FD  F2.
       01  R2 PIC X(2).
       SD  SF.
       01  SR.
           05  SK PIC 9.
           05  ST PIC X.
       SD  MF.
       01  MR.
           05  MK PIC 9.
           05  MT PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           OPEN OUTPUT F1 F2.
           MOVE "1A" TO R1.
           WRITE R1.
           MOVE "2B" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           PERFORM SORT-P 2 TIMES.
           PERFORM MERGE-P 2 TIMES.
           STOP RUN.
       SORT-P.
           SORT SF ON DESCENDING KEY SK USING F1 F2
               OUTPUT PROCEDURE IS S-OUT.
       MERGE-P.
           MERGE MF ON ASCENDING KEY MK USING F1 F2
               OUTPUT PROCEDURE IS M-OUT.
       S-OUT SECTION 60.
       S-1.
           GO TO S-2.
       S-2.
           DISPLAY "SORT FIRST".
           ALTER S-1 TO PROCEED TO S-3.
           GO TO S-4.
       S-3.
           DISPLAY "SORT LATER".
       S-4.
           RETURN SF AT END GO TO S-5.
           DISPLAY ST.
           GO TO S-4.
       S-5.
           EXIT.
       M-OUT SECTION 70.
       O-1.
           GO TO O-2.
       O-2.
           DISPLAY "MERGE FIRST".
           ALTER O-1 TO PROCEED TO O-3.
           GO TO O-4.
       O-3.
           DISPLAY "MERGE LATER".
       O-4.
           RETURN MF AT END GO TO O-5.
           DISPLAY MT.
           GO TO O-4.
       O-5.
           EXIT.
