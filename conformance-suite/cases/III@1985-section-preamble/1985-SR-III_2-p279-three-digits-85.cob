      *>--- conformance-case
      *> id: 1985-SR-III_2-p279-three-digits-85
      *> rules: [1985-SR-III.2-p279]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-III_2-p279-control-85
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p279: "A segment-number may be expressed either as
      *> a one or two digit number." The segment-number of the marked
      *> section header has three digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P279CTL.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM S-A.
           PERFORM S-B.
           STOP RUN.
<<     S-A SECTION 100.
       S-A-P.
           DISPLAY "SECTION 10".
       S-B SECTION 7.
       S-B-P.
           DISPLAY "SECTION 7".
