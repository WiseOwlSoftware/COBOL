      *>--- conformance-case
      *> id: suite85-segment-limit-zero
      *> rules: [1985-SR-XVI.2.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: w85_pb7035_segment_limit_1
      *> requires: [segment-limit-removed-2002,
      *>    segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.2.3.3 SR1: "Segment-number must be an integer ranging
      *> in value from 1 through 49." The marked line writes 0, the
      *> first value below the range, though a section may have the
      *> segment-number 0; its control writes 1, the first value of the
      *> range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGLIM0.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         SEGMENT-LIMIT IS 0.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 0.
       M-1.
           DISPLAY "LIMIT TAKEN".
           GO TO S60-1.
       S60-SEC SECTION 60.
       S60-1.
           DISPLAY "SEGMENT 60".
           STOP RUN.
