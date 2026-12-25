      *>--- conformance-case
      *> id: destination_without_a_validate_status
      *> rules: [SR-13.18.18.3-2, 2014-SR-13.18.18.2-2,
      *>    2002-SR-13.16.17.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR2: "The data description entry for the data
      *> item referenced by identifier-1 or any data item subordinate
      *> to identifier-1 shall not contain a VALIDATE-STATUS clause."
      *> The control of pb5577-validate-status-destination-receiver:
      *> the same program with the violation removed (the destination
      *> holds no VALIDATE-STATUS clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C168.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
<<        05 A PIC 9 DESTINATION OUT-G.
       01 OUT-G.
          05 OUT-A PIC 9.
          05 M PIC X.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
