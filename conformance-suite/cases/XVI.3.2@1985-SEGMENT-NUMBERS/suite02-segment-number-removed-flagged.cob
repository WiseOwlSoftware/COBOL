      *>--- conformance-case
      *> id: suite02-segment-number-removed-flagged
      *> rules: [1985-FMT-XVI.3.2.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-segment-number-removed-control
      *> constructs: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.1.1 p2: "The Segmentation module is an obsolete
      *> element in Standard COBOL because it is to be deleted from
      *> the next revision of Standard COBOL."
      *> §2002:F.1 item 1: "The following features that were
      *> classified as obsolete in the previous COBOL standard, have
      *> been removed from this International Standard". The line
      *> whose sequence number area reads << writes the segment-number
      *> of a section header, the one violation at 2002; it is legal
      *> at 85, where the same program is the 85 test of that rule.
      *> Its control suite02-segment-number-removed-control is the
      *> program without it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2SEG.
       PROCEDURE DIVISION.
<<     S1 SECTION 10.
       P0.
           DISPLAY "HERE".
           STOP RUN.
