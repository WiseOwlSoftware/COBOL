      *>--- conformance-case
      *> id: suite02-id-comment-removed-flagged
      *> rules: [1985-FMT-VI.3.2.1.1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-id-comment-removed-control
      *> constructs: [identification-comments-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.2 p2: "The AUTHOR paragraph, INSTALLATION
      *> paragraph, DATE-WRITTEN paragraph, DATE-COMPILED paragraph,
      *> and SECURITY paragraph are obsolete elements in Standard
      *> COBOL because they are to be deleted from the next revision
      *> of Standard"
      *> §2002:F.1 item 1: "The following features that were
      *> classified as obsolete in the previous COBOL standard, have
      *> been removed from this International Standard". The line
      *> whose sequence number area reads << writes the AUTHOR
      *> paragraph, the one violation at 2002; it is legal at 85,
      *> where the same program is the 85 test of that rule. Its
      *> control suite02-id-comment-removed-control is the program
      *> without it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2AUT.
<<     AUTHOR. PROGRAMMER.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "HERE".
           STOP RUN.
