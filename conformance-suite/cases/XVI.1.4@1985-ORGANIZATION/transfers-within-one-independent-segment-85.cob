      *>--- conformance-case
      *> id: transfers-within-one-independent-segment-85
      *> rules: [1985-GR-XVI.1.4.3-1, 1985-GR-XVI.1.4.3-2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.1.4.3: an independent segment is in its initial state
      *> when control comes to it (1) "as a result of the implicit
      *> transfer of control between consecutive statements from a
      *> segment with a different segment-number", (2) "as the result of
      *> the implicit transfer of control between a SORT or MERGE
      *> statement, in a segment with a different segment-number, and an
      *> associated input or output procedure in that independent
      *> segment". Here both transfers stay in segment 60, so the GO TO
      *> statements that A-1 altered keep their altered state:
      *>   control falls from A-SEC into B-SEC: FALL ALTERED;
      *>   the SORT statement of B-SEC goes to its input procedure
      *>     C-SEC: SORT ALTERED.
      *> A compiler that sets the initial state at each section of an
      *> independent segment, or at each start of an input procedure,
      *> shows INITIAL. (The segment is at its first use when M-1 goes
      *> to A-1, before the ALTER statements.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SEGSAMEW.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO A-1.
       M-9.
           STOP RUN.
       A-SEC SECTION 60.
       A-1.
           ALTER B-1 TO PROCEED TO B-3.
           ALTER C-1 TO PROCEED TO C-3.
       B-SEC SECTION 60.
       B-1.
           GO TO B-2.
       B-2.
           DISPLAY "FALL INITIAL".
           GO TO B-4.
       B-3.
           DISPLAY "FALL ALTERED".
       B-4.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS C-SEC
               OUTPUT PROCEDURE IS D-SEC.
           GO TO M-9.
       C-SEC SECTION 60.
       C-1.
           GO TO C-2.
       C-2.
           DISPLAY "SORT INITIAL".
           GO TO C-4.
       C-3.
           DISPLAY "SORT ALTERED".
       C-4.
           MOVE "Q" TO SR.
           RELEASE SR.
       D-SEC SECTION 60.
       D-1.
           RETURN SF AT END GO TO D-2.
           DISPLAY "RETURNED " SR.
           GO TO D-1.
       D-2.
           EXIT.
