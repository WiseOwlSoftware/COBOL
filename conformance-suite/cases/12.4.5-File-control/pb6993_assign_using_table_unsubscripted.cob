      *>--- conformance-case
      *> id: pb6993_assign_using_table_unsubscripted
      *> rules: [SR-12.4.5.2-7, SR-8.4.2.3.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - ASSIGN USING names a table element with no
      *> subscript. "Each table element reference shall be subscripted
      *> except when such reference appears" in seven contexts, none of
      *> them the ASSIGN clause.
      *>   cite.py: OK  §2023:8.4.2.3.3 SR5
      *>   cite.py: OK  §2014:8.4.1.2.2 SR5
      *> The refusal is COBOL2270 at each edition that has the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
