      *>--- conformance-case
      *> id: pb6993_record_depending_subscript_non_table
      *> rules: [SR-13.18.43.3-6, SR-8.4.2.3.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the RECORD clause's DEPENDING ON operand R-LEN
      *> is subscripted but neither it nor an item it is subordinate to
      *> has an OCCURS clause. "If a subscript is specified, the data
      *> description entry describing qualified-data-name-1 [...] shall
      *> contain an OCCURS clause or shall be subordinate to a data
      *> description entry that contains an OCCURS clause."
      *>   cite.py: OK  §2023:8.4.2.3.3 SR2
      *> COBOL2096.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993R4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993RN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (1).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 R-LEN PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
