      *>--- conformance-case
      *> id: cd-output-second-validation-entry-ok
      *> rules: [2002-SR-A.1.2.2-9]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of cd-output-second-validation-entry: the second
      *> record has no level 88 entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDVEC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT
           STATUS KEY IS CO-ST.
       01  OUT-1 PIC X(10) VALUE SPACE.
       01  OUT-2.
           02  OUT-2-A PIC X(8).
           02  OUT-2-B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
