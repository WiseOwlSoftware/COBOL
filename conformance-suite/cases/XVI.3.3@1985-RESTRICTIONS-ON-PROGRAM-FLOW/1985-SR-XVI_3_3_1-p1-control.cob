      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_1-p1-control
      *> rules: [1985-SR-XVI.3.3.1-p1, 1985-GR-VI.6.7.4-2]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XVI_3_3_1-p1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P09BC.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
<<         ALTER SW TO PROCEED TO I-ALT.
           PERFORM IND-SEC.
           STOP RUN.
       IND-SEC SECTION 49.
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
