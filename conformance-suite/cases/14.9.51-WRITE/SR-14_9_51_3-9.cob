      *>--- conformance-case
      *> id: SR-14_9_51_3-9
      *> rules: [SR-14.9.51.3-9, 2014-SR-14.9.47.2-9,
      *>    2002-SR-14.8.47.2-9]
      *> accept: {from: 2002}
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR9 (§2014:14.9.47.2 SR9 and §2002:14.8.47.2
      *> SR9 the same) restricts the subscript of a bit item when "the
      *> FILE phrase is specified": it consists of "only fixed-point
      *> numeric literals or arithmetic expressions in which all
      *> operands are fixed-point numeric literals".
      *> REC1: with the FILE phrase the subscript is an expression of
      *> two literals. REC2: it is a literal. REC3: the statement names
      *> the record and has no FILE phrase, so the subscript may be a
      *> data item. The third record is the second element, not the
      *> record written before it.
      *> Fails when a compiler refuses an expression of literals, or a
      *> data item as subscript in the statement without the FILE
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRBITF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "BITF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC 1(8) USAGE IS BIT.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ENT PIC 1(8) USAGE IS BIT OCCURS 3 TIMES.
       01  IX PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00000000" TO ENT(1)
           MOVE B"10110001" TO ENT(2)
           MOVE B"01001110" TO ENT(3)
           OPEN OUTPUT F1
           WRITE FILE F1 FROM ENT(1 + 1)
           WRITE FILE F1 FROM ENT(3)
           WRITE F1-REC FROM ENT(IX)
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF1"
           END-READ
           IF F1-REC = B"10110001"
               DISPLAY "REC1 OK"
           ELSE
               DISPLAY "REC1 BAD"
           END-IF
           READ F1
               AT END DISPLAY "EOF2"
           END-READ
           IF F1-REC = B"01001110"
               DISPLAY "REC2 OK"
           ELSE
               DISPLAY "REC2 BAD"
           END-IF
           READ F1
               AT END DISPLAY "EOF3"
           END-READ
           IF F1-REC = B"10110001"
               DISPLAY "REC3 OK"
           ELSE
               DISPLAY "REC3 BAD"
           END-IF
           CLOSE F1
           STOP RUN.
