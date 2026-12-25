      *>--- conformance-case
      *> id: pb1360-display-directive-continued-fixed
      *> rules: [SR-7.3.12.3-1, SR-7.3.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb1360-display-directive-continued-fixed-control
      *> source-format: fixed
      *>---
      *> §2023:7.3.12.3 SR1: "The DISPLAY directive shall begin on a new
      *> line and shall be specified entirely on that line." The marked
      *> line continues one.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DISPL.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DISPLAY "AAAA"
<<    -    "BBB"
       >>DISPLAY 2 * 3
       >>DISPLAY 1 + 1
           DISPLAY "DONE"
           STOP RUN.
