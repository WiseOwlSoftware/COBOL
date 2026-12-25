      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_1-p1-at-50
      *> rules: [1985-SR-XVI.3.3.1-p1, 1985-GR-VI.6.7.4-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "segment-numbers and the reference stand in the text"}
      *> control: 1985-SR-XVI_3_3_1-p1-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.3.3.1: "A GO TO statement in a section whose
      *> segment-number is greater than or equal to 50 must not be
      *> referred to by an ALTER statement in a section with a different
      *> segment-number."
      *> The ALTER statement stands in segment 0, the GO TO statement of
      *> SW in segment 50, the lowest number of the rule; in the control
      *> in segment 49.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P09E.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
<<         ALTER SW TO PROCEED TO I-ALT.
           PERFORM IND-SEC.
           STOP RUN.
       IND-SEC SECTION 50.
       I-0.
           DISPLAY "I-0".
       SW.
           GO TO I-NORM.
       I-NORM.
           DISPLAY "NORMAL".
           GO TO I-X.
       I-ALT.
           DISPLAY "ALTERED".
       I-X.
           EXIT.
