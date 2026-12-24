      *>--- conformance-case
      *> id: pb5577-validate-condition-reads-other-occurrence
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
      *> (§2023:14.9.50.4 GR6 a). The operand here is one occurrence of a
      *> table, and the INVALID clauses read QTY (1) and QTY (2): the
      *> occurrence inside the operand reads its default, the one outside
      *> it reads its content.
      *>   QTY X(2) DEFAULT "DF"
      *>   T1 INVALID WHEN QTY (1) = "DF", T2 INVALID WHEN QTY (2) = "DF"
      *> Expected, case by case (QTY (1) spaces, QTY (2) "AB"):
      *>  1 VALIDATE ENT (2): T1 (2) reads QTY (1), outside the operand:
      *>    its content, spaces; T2 (2) reads QTY (2), "AB": nothing raised.
      *>  2 VALIDATE ENT (1): T1 (1) reads QTY (1), inside the operand and
      *>    all spaces, so its default "DF": RELATION.
      *> (QTY (1) "AB", QTY (2) spaces:)
      *>  3 VALIDATE ENT (2): T2 (2) reads the default of QTY (2): RELATION.
      *>  4 VALIDATE ENT (1): T2 (1) reads QTY (2)'s content: nothing raised.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 2.
             10 QTY PIC X(2) DEFAULT "DF".
             10 T1  PIC X INVALID WHEN QTY (1) = "DF".
             10 T2  PIC X INVALID WHEN QTY (2) = "DF".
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
           MOVE "  AAABAA" TO TBL
           DISPLAY "1 ENT (2)"
           VALIDATE ENT (2)
           DISPLAY "2 ENT (1)"
           VALIDATE ENT (1)
           MOVE "ABAA  AA" TO TBL
           DISPLAY "3 ENT (2)"
           VALIDATE ENT (2)
           DISPLAY "4 ENT (1)"
           VALIDATE ENT (1)
           DISPLAY "done"
           STOP RUN.
