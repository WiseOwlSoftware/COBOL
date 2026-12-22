      *>--- conformance-case
      *> id: pb5577-validate-status-table-entry
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR7: "If identifier-2 references a data item
      *> whose data description entry is not subject to any OCCURS
      *> clause, the VALIDATE-STATUS clause shall not be specified in an
      *> entry that is subject to any OCCURS clause." (kb/Work PB5577)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTBLENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
       01 MSGS.
          05 M PIC X OCCURS 3 VALIDATE-STATUS "E" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
           VALIDATE REC
           STOP RUN.
