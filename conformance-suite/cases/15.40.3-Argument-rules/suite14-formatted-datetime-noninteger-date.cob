      *>--- conformance-case
      *> id: suite14-formatted-datetime-noninteger-date
      *> rules: [2014-AR-15.36.2-3, AR-15.40.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.36.2 AR3: "Argument-2 shall be a value in integer date
      *> form."
      *> Argument-2 is an item with a decimal place, which is no integer
      *> date.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WQMYQ7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       01 D PIC 9(5)V9 VALUE 1.5.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D 1) TO T
           STOP RUN.
