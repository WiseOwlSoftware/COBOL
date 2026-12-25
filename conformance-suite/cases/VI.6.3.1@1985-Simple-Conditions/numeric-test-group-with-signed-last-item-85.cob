      *>--- conformance-case
      *> id: numeric-test-group-with-signed-last-item-85
      *> rules: [1985-GR-VI.6.3.1.2-p5]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: numeric-test-group-with-signed-last-item-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2: "The NUMERIC test cannot be used with an item
      *> whose data description describes the item as alphabetic or as a
      *> group item composed of elementary items whose data description
      *> indicates the presence of operational sign(s)." S4, the last
      *> elementary item of the group GS and one of its subordinate
      *> group S2, is signed; the others are not. Fails if only the
      *> first elementary item, or only the entries directly subordinate
      *> to GS, are examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NTGSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GS.
           05  S1 PIC XX VALUE "12".
           05  S2.
               10  S3 PIC 9 VALUE 3.
               10  S4 PIC S9 VALUE 4.
       PROCEDURE DIVISION.
       P1.
<<         IF GS IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
