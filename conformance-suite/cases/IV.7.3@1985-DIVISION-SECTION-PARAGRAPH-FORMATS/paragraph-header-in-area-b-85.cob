      *>--- conformance-case
      *> id: paragraph-header-in-area-b-85
      *> rules: [1985-SR-IV.7.3.3-p2, 1985-SR-IV.7.2-p5,
      *>    1985-SR-IV.7.2-p9]
      *> flag: {kind: syntax, at: [85]}
      *> control: paragraph-header-in-area-b-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.7.3.3 p2: "The paragraph header or paragraph-name
      *> starts in area A of any line following the first line of a
      *> division or a section." The marked paragraph header begins in
      *> area B, in character position 12. Fails if only the place of a
      *> paragraph-name is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHDRB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<         SOURCE-COMPUTER.
           SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "HEADER".
           STOP RUN.
