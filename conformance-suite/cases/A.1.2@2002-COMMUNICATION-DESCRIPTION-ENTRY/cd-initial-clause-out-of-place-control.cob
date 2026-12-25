      *>--- conformance-case
      *> id: cd-initial-clause-out-of-place-control
      *> rules: [2002-SR-A.1.2.2-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of cd-initial-clause-out-of-place: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDINITC.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD CM-IN FOR INITIAL INPUT
           SYMBOLIC QUEUE IS SQ
           MESSAGE COUNT IS MC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
