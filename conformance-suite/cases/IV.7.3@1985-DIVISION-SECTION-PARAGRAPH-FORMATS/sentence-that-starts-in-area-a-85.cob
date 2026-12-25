      *>--- conformance-case
      *> id: sentence-that-starts-in-area-a-85
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: sentence-that-starts-in-area-a-85-control
      *>---
      *> §1985:IV.7.3.3 p3: "Successive sentences or entries either
      *> begin in area B of the same line as the preceding sentence or
      *> entry or in area B of the next nonblank line that is not a
      *> comment line." The sentence of the marked line begins in area
      *> A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENTAREA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
<<     DISPLAY "B".
           STOP RUN.
