      *>--- conformance-case
      *> id: floating_comment_line_between_fixed_form_parts
      *> rules: [2002-SR-6.2.4-p8, 2014-SR-6.3.4-p8, SR-6.3.5-p7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.3.5 (§2014:6.3.4, §2002:6.2.4): "Comment lines and
      *> blank lines may be interspersed among lines containing the
      *> parts of a literal." A comment line is identified by a fixed
      *> or by a floating comment indicator (§2023:6.3.7.2,
      *> §2014:6.3.6.1, §2002:6.2.6.1). A line with *> as the first
      *> character-string of its program-text area stands between the
      *> parts of each literal. A has the floating continuation
      *> indicator: AB and CD. B is filled to margin R and has the
      *> fixed one: 43 characters and YZ. Fails if only a line with
      *> an indicator in the indicator area is passed over.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FCBFP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AB"-
           *> A COMMENT LINE
           "CD".
       01 B PIC X(45) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFG
           *> A COMMENT LINE
      -    "YZ".
       PROCEDURE DIVISION.
       P1.
           DISPLAY A
           DISPLAY B
           STOP RUN.
