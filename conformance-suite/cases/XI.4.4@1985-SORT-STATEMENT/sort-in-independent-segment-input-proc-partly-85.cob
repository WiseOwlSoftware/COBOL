      *>--- conformance-case
      *> id: sort-in-independent-segment-input-proc-partly-85
      *> rules: [1985-GR-XI.4.4.4-14, 1985-SR-XVI.3.3.4-L2.1,
      *>    1985-SR-XVI.3.3.4-L2.2]
      *> flag: {kind: syntax, at: [85], why: "the segment-numbers are in the section headers", conflict: "the procedures the SORT statement names and the segment-number of a section they are in"}
      *> control: sort-in-independent-segment-input-proc-partly-85-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR14b: "If a SORT statement appears in an
      *> independent segment, then any input procedures or output
      *> procedures referenced by that SORT statement must be contained:"
      *> totally within non-independent segments, or "Wholly within the
      *> same independent segment as that SORT statement." The SORT is in
      *> the independent segment 60. Its input procedure is IN-1, in
      *> segment 10, THRU IN-2, in segment 60: neither. The two lines
      *> marked << disagree; in the control, which marks the same places,
      *> they agree. A compiler that checks each section alone, and lets
      *> it be either non-independent or in the segment of the SORT,
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21IF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "M21IFW.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION 60.
       M1.
           SORT SF ON ASCENDING KEY S-K
<<             INPUT PROCEDURE IS IN-1 THRU IN-2
               OUTPUT PROCEDURE IS OUT-1.
           STOP RUN.
<<     IN-1 SECTION 10.
       I1.
           MOVE "2" TO S-K.
           RELEASE S-R.
       IN-2 SECTION 60.
       I2.
           MOVE "1" TO S-K.
           RELEASE S-R.
       OUT-1 SECTION 60.
       O1.
           RETURN SF AT END DISPLAY "NONE".
           DISPLAY "FIRST " S-K.
           RETURN SF AT END DISPLAY "NONE".
           DISPLAY "SECOND " S-K.
