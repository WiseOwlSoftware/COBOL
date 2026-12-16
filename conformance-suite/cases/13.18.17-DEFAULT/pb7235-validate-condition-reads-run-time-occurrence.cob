      *>--- conformance-case
      *> id: pb7235-validate-condition-reads-run-time-occurrence
      *> rules: [GR-13.18.17.4-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1: a reference to an element of the
      *> operand reads its default value once one is established. The
      *> operand is one occurrence of a table, ENT (2), and T1's INVALID
      *> clause reads QTY (K): whether that occurrence lies in the operand
      *> is known only at run time, which the VALIDATE statement does not
      *> decide, so it is refused by name (COBOL7363), never run reading
      *> the content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7235RT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 1.
       01 TBL.
          05 ENT OCCURS 2.
             10 QTY PIC X(2) DEFAULT "DF".
             10 T1  PIC X INVALID WHEN QTY (K) = "DF".
       PROCEDURE DIVISION.
           VALIDATE ENT (2)
           STOP RUN.
