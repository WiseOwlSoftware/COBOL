      *>--- conformance-case
      *> id: pb7235-validate-condition-reads-run-time-occurrence
      *> rules: [GR-13.18.17.4-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.17.4 GR1: once a default value is established
      *> for a data item, "any subsequent reference to that data item
      *> during the execution of the current VALIDATE statement uses the
      *> default value rather than the actual content of the item". A
      *> default is established only for the operand's own data items
      *> (§2023:14.9.50.4 GR6 a). The operand is one occurrence of a
      *> table and T1's INVALID clause reads QTY (K): whether QTY (K) is
      *> inside the operand depends on K at the time of the check.
      *>   QTY X(2) DEFAULT "DF", T1 INVALID WHEN QTY (K) = "DF"
      *> Expected, case by case (QTY (1) spaces, QTY (2) spaces):
      *>  1 K = 1, VALIDATE ENT (2): T1 (2) reads QTY (1), outside the
      *>    operand: its content, spaces: nothing raised.
      *>  2 K = 2, VALIDATE ENT (2): QTY (2) is inside and all spaces, so
      *>    its default "DF": RELATION.
      *>  3 K = 1, VALIDATE ENT (1): QTY (1) inside: RELATION.
      *>  4 K = 2, VALIDATE ENT (1): QTY (2) outside: nothing raised.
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
       DECLARATIVES.
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "  A  A" TO TBL
           MOVE 1 TO K
           DISPLAY "1 K 1, ENT (2)"
           VALIDATE ENT (2)
           MOVE 2 TO K
           DISPLAY "2 K 2, ENT (2)"
           VALIDATE ENT (2)
           MOVE 1 TO K
           DISPLAY "3 K 1, ENT (1)"
           VALIDATE ENT (1)
           MOVE 2 TO K
           DISPLAY "4 K 2, ENT (1)"
           VALIDATE ENT (1)
           DISPLAY "done"
           STOP RUN.
