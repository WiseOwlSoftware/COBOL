      *>--- conformance-case
      *> id: pb5577-validate-status-in-operand
      *> rules: [SR-14.9.50.3-3, 2014-SR-14.9.46.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.50.3 SR3: "The data description entry for the data
      *> item referenced by identifier-1 or any data item subordinate to
      *> identifier-1 shall not contain a VALIDATE-STATUS clause
      *> referencing identifier-1 or an item subordinate to
      *> identifier-1." M is subordinate to REC and names A. (kb/Work
      *> PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSINOPND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
