      *>--- conformance-case
      *> id: 1985-SR-III_2-p279-letter-control-85
      *> rules: [1985-SR-III.2-p279]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p279: "Segment-numbers may contain only the
      *> characters '0','1', ... , '9'." The section headers have no
      *> segment-number and a segment-number of one digit.
      *> Expected: each section is performed. The control of
      *> 1985-SR-III_2-p279-letter-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P279LCT.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM S-A.
           PERFORM S-B.
           STOP RUN.
       S-A SECTION.
       S-A-P.
           DISPLAY "SECTION A".
       S-B SECTION 7.
       S-B-P.
           DISPLAY "SECTION B".
