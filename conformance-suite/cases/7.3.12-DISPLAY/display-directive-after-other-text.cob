      *>--- conformance-case
      *> id: display-directive-after-other-text
      *> rules: [SR-7.3.12.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_display_directives_well_formed
      *> source-format: fixed
      *>---
      *> §2023:7.3.12.3 SR1: "The DISPLAY directive shall begin on a new
      *> line and shall be specified entirely on that line." Here it
      *> follows the paragraph-name on one line.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DISPL.
       PROCEDURE DIVISION.
<<     MAIN-P. >>DISPLAY "AAAA" "BBB"
       >>DISPLAY 2 * 3
       >>DISPLAY 1 + 1
           DISPLAY "DONE"
           STOP RUN.
