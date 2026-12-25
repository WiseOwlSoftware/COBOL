      *>--- conformance-case
      *> id: r85-usage-computational-group-of-alphanumeric
      *> rules: [1985-SR-VI.5.14.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the USAGE of the group and its item"}
      *> control: r85-usage-computational-group-of-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.14.3 SR3: "An elementary data item whose declaration
      *> contains, or an elementary data item subordinate to a group
      *> item whose declaration contains, a USAGE clause specifying
      *> BINARY, COMPUTATIONAL, or PACKED-DECIMAL must be declared with
      *> a PICTURE character-string that describes a numeric item".
      *> The group G is computational and its item X is described with
      *> PIC X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85UGA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G USAGE IS COMPUTATIONAL.
<<         05  X PIC X.
           05  N PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO N.
           IF N = 1 DISPLAY "ONE".
           STOP RUN.
