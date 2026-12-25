      *>--- conformance-case
      *> id: pb6007-perform-reach-out-and-back-85-control
      *> rules: [1985-SR-XVI.3.3.2-p1, 1985-SR-XVI.3.3.2-1]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of pb6007-perform-reach-out-and-back-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6007PRC.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO MRG-1.
       MRG-SEC SECTION 10.
       MRG-1.
           PERFORM O30 THRU O60.
           DISPLAY "DONE".
           STOP RUN.
       O20 SECTION 20.
       O20-1.
           DISPLAY "O20".
           GO TO O30-X.
       O30 SECTION 30.
       O30-1.
           GO TO O20-1.
       O30-X.
           DISPLAY "O30-X".
       O60 SECTION 40.
       O60-1.
           DISPLAY "O60".
