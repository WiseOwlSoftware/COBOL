      *>--- conformance-case
      *> id: suite14-formatted-date-noninteger-date
      *> rules: [2014-AR-15.35.2-3, AR-15.39.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.35.2 AR3: "Argument-2 shall be a value in integer date
      *> form."
      *> 1.5 is no integer, and integer date form is a positive integer
      *> (§2014:15.5.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFWTWGD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-DATE("YYYYMMDD" 1.5) TO T
           STOP RUN.
