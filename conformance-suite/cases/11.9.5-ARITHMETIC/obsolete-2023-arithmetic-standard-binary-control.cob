      *>--- conformance-case
      *> id: obsolete-2023-arithmetic-standard-binary-control
      *> rules: [GR-11.9.5.2-2, GR-11.9.11.2-2, GR-8.8.1.4.1-p1,
      *>    GR-8.8.1.4.2-p1, DOC-A.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-2]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2023-arithmetic-standard-binary: the
      *> program without the obsolete element, which has the place
      *> marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       OPTIONS.
<<         ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
