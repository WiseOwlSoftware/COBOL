      *>--- conformance-case
      *> id: obsolete-2023-literal-continuation-control
      *> rules: [SR-6.3.5-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of obsolete-2023-literal-continuation: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY
<<         "ABCD".
           STOP RUN.
