      *>--- conformance-case
      *> id: pb807-display-directive-concatenation
      *> rules: [SR-7.3.3-10]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_display_directives_well_formed
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR10: "A literal in a compiler directive shall not
      *> be specified as a concatenation expression".
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DISPL.
       PROCEDURE DIVISION.
       MAIN-P.
<<     >>DISPLAY "AAAA" & "BBB"
       >>DISPLAY 2 * 3
       >>DISPLAY 1 + 1
           DISPLAY "DONE"
           STOP RUN.
