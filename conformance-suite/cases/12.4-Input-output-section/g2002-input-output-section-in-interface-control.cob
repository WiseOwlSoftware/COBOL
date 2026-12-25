      *>--- conformance-case
      *> id: g2002-input-output-section-in-interface-control
      *> rules: [SR-12.4.3-1, 2014-SR-12.4.2-1, 2002-SR-12.3.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-input-output-section-in-interface:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IOSIFBK.
       ENVIRONMENT DIVISION.
       END INTERFACE IOSIFBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSMNBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM IOSMNBK.
