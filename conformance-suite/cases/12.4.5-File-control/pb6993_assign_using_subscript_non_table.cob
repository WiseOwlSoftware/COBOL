      *>--- conformance-case
      *> id: pb6993_assign_using_subscript_non_table
      *> rules: [SR-12.4.5.2-7, SR-8.4.2.3.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the ASSIGN USING operand F-NAME is subscripted
      *> but neither it nor an item it is subordinate to has an OCCURS
      *> clause. "If a subscript is specified, the data description
      *> entry describing qualified-data-name-1 [...] shall contain an
      *> OCCURS clause or shall be subordinate to a data description
      *> entry that contains an OCCURS clause."
      *>   cite.py: OK  §2023:8.4.2.3.3 SR2
      *> COBOL2096.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (1)
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 F-NAME PIC X(11).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
