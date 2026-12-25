      *>--- conformance-case
      *> id: 1985-GR-VI_3_1-p1-division-85
      *> rules: [1985-GR-VI.3.1-p1, 1985-SR-IV.7.1-p3,
      *>    1985-SR-IV.5.2-p1, 1985-SR-VI.2.2-p1, 1985-SR-X.2.2-p1]
      *> flag: {kind: syntax, at: [85], why: "the text lacks it"}
      *> control: 1985-GR-VI_3_1-p1-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.3.1 p1: "The Identification Division is required in a
      *> COBOL source program." The whole division is left out: the
      *> program begins at the marked header of the Procedure Division.
<<     PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "IDENTIFIED".
           STOP RUN.
