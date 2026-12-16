      *>--- conformance-case
      *> id: suite02-go-to-optional-flagged
      *> rules: [1985-FMT-VI.6.15.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-go-to-optional-control
      *> constructs: [bare-goto-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.15.1 p1: "The GO TO statement causes control to be
      *> transferred from one part of the Procedure Division to
      *> another. The optionality of procedure-name-1 in format 1 of
      *> the GO TO statement"
      *> §2002:F.1 item 1: "classified as obsolete in the previous
      *> COBOL standard, have been removed from this International
      *> Standard"
      *> The line whose sequence number area reads << writes the GO TO
      *> statement without a procedure-name, the one violation at 2002;
      *> it is legal at 85, where the same program is the 85 test of
      *> that rule. Its control suite02-go-to-optional-control is the
      *> program without it: the GO TO of the paragraph names its
      *> procedure-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW2GTO.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
<<         GO TO.
