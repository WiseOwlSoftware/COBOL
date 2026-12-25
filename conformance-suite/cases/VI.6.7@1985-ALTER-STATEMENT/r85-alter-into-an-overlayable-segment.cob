      *>--- conformance-case
      *> id: r85-alter-into-an-overlayable-segment
      *> rules: [1985-GR-VI.6.7.4-2]
      *> accept: [85]
      *> requires: [segment-limit-removed-2002,
      *>    segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.4 GR2: "All other uses of the ALTER statement are
      *> valid and are performed even if procedure-name-1 is in an
      *> overlayable fixed segment."
      *> With SEGMENT-LIMIT IS 10 the segment 20 is an overlayable
      *> fixed segment. The ALTER statement of the segment 0 changes
      *> its paragraph SW, another segment is executed, and the GO TO
      *> of SW then goes to the new procedure-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ALOV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           SEGMENT-LIMIT IS 10.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM S20.
           ALTER SW TO PROCEED TO I-ALT.
           PERFORM S30.
           PERFORM S20.
           STOP RUN.
       S20 SECTION 20.
       SW.
           GO TO I-NORM.
       I-NORM.
           DISPLAY "NORMAL".
           GO TO I-X.
       I-ALT.
           DISPLAY "ALTERED".
       I-X.
           EXIT.
       S30 SECTION 30.
       T-1.
           DISPLAY "SEGMENT 30".
