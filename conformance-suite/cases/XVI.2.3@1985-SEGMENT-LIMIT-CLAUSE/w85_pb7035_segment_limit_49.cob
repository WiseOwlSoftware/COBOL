      *>--- conformance-case
      *> id: w85_pb7035_segment_limit_49
      *> rules: [1985-SR-XVI.2.3.3-1]
      *> accept: [85]
      *> requires: [segment-limit-removed-2002, segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7035): a segment-limit at the end
      *> of the legal range. §1985:XVI.2.3.3 SR1 "Segment-number must
      *> be an integer ranging in value from 1 through 49." This
      *> program names 49; the sections carry segment-numbers 0 and
      *> 60, so the program runs the same whatever the limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035L49.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           SEGMENT-LIMIT IS 49.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 0.
       M-1.
           DISPLAY "LIMIT 49".
           GO TO S60-1.
       S60-SEC SECTION 60.
       S60-1.
           DISPLAY "SEGMENT 60".
           STOP RUN.
