      *>--- conformance-case
      *> id: g2-value-sr9-table-format-condition
      *> rules: [2002-SR-13.16.61.2-9, 2014-SR-13.18.63.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR9: "Formats 1 and 2 shall not be
      *> specified in a condition-name entry." A-ONE's VALUE clause
      *> is format 2 (table): literal FROM (subscript). A prohibiting
      *> syntax rule, so the program shall be refused (COBOL7987).
      *> Before kb/Work PB5713 the entry bound a condition with no
      *> value, and SET A-ONE (3) TO TRUE crashed the compiler.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V9TF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC 9 OCCURS 3.
              88 A-ONE VALUE 1 FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           SET A-ONE (3) TO TRUE
           DISPLAY "NOT REFUSED".
           STOP RUN.
