      *>--- conformance-case
      *> id: 1985-SR-III_2-p279-control-85
      *> rules: [1985-SR-III.2-p279]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p279: "Segment-numbers may contain only the
      *> characters '0','1', ... , '9'. A segment-number may be
      *> expressed either as a one or two digit number."
      *> Two sections have a segment-number of two digits (the marked
      *> one) and of one digit. Expected: each section is performed.
      *> The control of 1985-SR-III_2-p279-three-digits-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P279CTL.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM S-A.
           PERFORM S-B.
           STOP RUN.
<<     S-A SECTION 10.
       S-A-P.
           DISPLAY "SECTION 10".
       S-B SECTION 7.
       S-B-P.
           DISPLAY "SECTION 7".
