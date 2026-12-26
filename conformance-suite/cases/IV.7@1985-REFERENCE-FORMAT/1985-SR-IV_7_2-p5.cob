      *>--- conformance-case
      *> id: 1985-SR-IV_7_2-p5
      *> rules: [1985-SR-IV.7.2-p5, 1985-SR-IV.7.2-p10,
      *>    1985-SR-IV.7.3.3-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-IV_7_2-p5-control
      *>---
      *> §1985:IV.7.2 p5: "Margin B is between the 11th and 12th
      *> character positions of a line." Area B "begins immediately to
      *> the right of margin B" (p10). The marked statement, the first
      *> sentence of its paragraph, begins in position 11, which is the
      *> last of area A.
      *> Fails if area B is taken to begin at position 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09AR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 G.
              05 B PIC X(4) VALUE "BBBB".
       PROCEDURE DIVISION.
       MAIN-P.
<<        DISPLAY "1 " A.
           STOP RUN.
