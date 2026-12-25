      *>--- conformance-case
      *> id: suite85-segment-limit-not-an-integer
      *> rules: [1985-SR-XVI.2.3.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: w85_pb7035_segment_limit_1
      *> requires: [segment-limit-removed-2002,
      *>    segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.2.3.3 SR1: "Segment-number must be an integer ranging
      *> in value from 1 through 49." The marked line writes 10.5, a
      *> value between 1 and 49 that is no integer; its control writes
      *> an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGLIMF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         SEGMENT-LIMIT IS 10.5.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 0.
       M-1.
           DISPLAY "LIMIT TAKEN".
           GO TO S60-1.
       S60-SEC SECTION 60.
       S60-1.
           DISPLAY "SEGMENT 60".
           STOP RUN.
