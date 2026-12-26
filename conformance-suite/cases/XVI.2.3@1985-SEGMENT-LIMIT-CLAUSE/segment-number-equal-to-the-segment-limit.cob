      *>--- conformance-case
      *> id: segment-number-equal-to-the-segment-limit
      *> rules: [1985-GR-XVI.2.3.4-2]
      *> accept: [85]
      *> requires: [segment-limit-removed-2002,
      *>    segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.2.3.4 GR2: "Those segments having segment-numbers
      *> from the segment-limit through 49 are considered as
      *> overlayable fixed segments." The segment 20 is the
      *> segment-limit itself. A fixed segment is always in its
      *> last-used state, so the GO TO that the first PERFORM alters
      *> is still altered in the second: FIRST, then LATER. A
      *> compiler that begins the overlayable fixed segments after
      *> the segment-limit, and gives the segment 20 its initial
      *> state at each entry as an independent segment, shows FIRST
      *> twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133SEGL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER
           SEGMENT-LIMIT IS 20.
       PROCEDURE DIVISION.
       MAIN-CTL SECTION 00.
       M-1.
           PERFORM S20.
           PERFORM S20.
           STOP RUN.
       S20 SECTION 20.
       S20-A.
           GO TO S20-FIRST.
       S20-FIRST.
           DISPLAY "FIRST".
           ALTER S20-A TO PROCEED TO S20-LATER.
           GO TO S20-EXIT.
       S20-LATER.
           DISPLAY "LATER".
       S20-EXIT.
           EXIT.
