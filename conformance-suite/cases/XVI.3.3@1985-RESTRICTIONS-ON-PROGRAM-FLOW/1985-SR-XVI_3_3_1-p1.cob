      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_1-p1
      *> rules: [1985-SR-XVI.3.3.1-p1, 1985-GR-VI.6.7.4-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: 1985-SR-XVI_3_3_1-p1-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.4 GR2 and §1985:XVI.3.3.1: "A GO TO statement in
      *> a section whose segment-number is greater than or equal to 50
      *> must not be referred to by an ALTER statement in a section
      *> with a different segment-number."
      *> The ALTER statement of the section MAIN-SEC, whose
      *> segment-number is 0, refers to the GO TO statement of SW in
      *> the segment 60.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P09B.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
<<         ALTER SW TO PROCEED TO I-ALT.
           PERFORM IND-SEC.
       GSW.
           GO TO G-NORM.
       G-NORM.
           DISPLAY "GSW NOT ALTERED".
           STOP RUN.
       G-ALT.
           DISPLAY "GSW ALTERED".
           STOP RUN.
       IND-SEC SECTION 60.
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
