      *>--- conformance-case
      *> id: destination-names-a-validate-status-item
      *> rules: [SR-13.18.18.3-2, 2014-SR-13.18.18.2-2,
      *>    2002-SR-13.16.17.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: destination_names_an_item_without_validate_status
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.3 SR2: "The data description entry for the data
      *> item referenced by identifier-1 or any data item subordinate
      *> to identifier-1 shall not contain a VALIDATE-STATUS clause."
      *> The entry of identifier-1, M, itself has a VALIDATE-STATUS
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N013.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
           05 A PIC 9 DESTINATION
<<             M.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           DISPLAY "DONE"
           STOP RUN.
