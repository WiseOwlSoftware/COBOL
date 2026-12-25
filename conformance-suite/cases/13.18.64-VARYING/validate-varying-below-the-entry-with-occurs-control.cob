      *>--- conformance-case
      *> id: validate-varying-below-the-entry-with-occurs-control
      *> rules: [SR-13.18.64.3-1, 2014-SR-13.18.64.2-1,
      *>    2002-SR-13.16.62.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR1 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "The entry containing the VARYING clause shall also
      *> contain an OCCURS clause"
      *> The control of validate-varying-below-the-entry-with-occurs:
      *> the VARYING clause stands in the entry with the OCCURS clause.
      *> VARYING is an obsolete element at 2023, so its place is marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503VC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
<<         05  O OCCURS 2 VARYING I.
               10  B PIC 9.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE "12" TO REC
           VALIDATE REC
           DISPLAY "VALIDATED " REC
           STOP RUN.
