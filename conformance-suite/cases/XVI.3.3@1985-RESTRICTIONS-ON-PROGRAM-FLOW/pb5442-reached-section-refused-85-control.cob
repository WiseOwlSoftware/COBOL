      *>--- conformance-case
      *> id: pb5442-reached-section-refused-85-control
      *> rules: [1985-SR-XVI.3.3.2-p1, 1985-SR-XVI.3.3.2-2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of pb5442-reached-section-refused-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5442RRC.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM A-SEC THRU C-SEC.
           DISPLAY "DONE".
           STOP RUN.
       A-SEC SECTION 60.
       A-1.
           DISPLAY "A".
           GO TO B-1.
       B-SEC SECTION 60.
       B-1.
           DISPLAY "B".
       C-SEC SECTION 60.
       C-1.
           DISPLAY "C".
