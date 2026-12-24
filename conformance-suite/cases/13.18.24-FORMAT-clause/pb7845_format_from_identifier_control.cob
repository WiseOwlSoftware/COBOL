      *>--- conformance-case
      *> id: pb7845_format_from_identifier_control
      *> rules: [SR-13.18.24.3-2, SR-13.18.24.3-3, 2014-SR-13.18.24.2-2, 2014-SR-13.18.24.2-3, 2002-SR-13.16.22.2-2,
      *>     2002-SR-13.16.22.2-3]
      *> accept: {from: 2002}
      *> constructs: [format-clause-2002]
      *> requires: [A.4.8, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The control of the pb7845-format-* cases: the FROM identifier of WRITE FILE and of WRITE record-name-1 is a
      *> group of two display items, whose entry has no REDEFINES or RENAMES clause and no item of class index, object or
      *> pointer (2002 13.16.22.2 SR2 and SR3), so both statements are legal. The two records are eight characters each.
      *> Why it can fail: the rules asked of the other entries of the program (Q, which holds what they forbid and is no
      *> operand of the file).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7845X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7845X.DAT".
           SELECT G ASSIGN TO "PB7845Y.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           FORMAT CHARACTER DATA.
       FD  G RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
           FORMAT CHARACTER DATA.
       01  G-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  S.
           05  A PIC X(4) VALUE "ABCD".
           05  B PIC X(4) VALUE "EFGH".
       01  Q.
           05  QA PIC X(4).
           05  QB REDEFINES QA PIC X(4).
           05  QX USAGE INDEX.
       01  T PIC X(8).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           WRITE FILE F FROM S.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO T AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "F " T.
           CLOSE F.
           OPEN OUTPUT G.
           WRITE G-REC FROM S.
           CLOSE G.
           OPEN INPUT G.
           READ G AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY "G " G-REC.
           CLOSE G.
           STOP RUN.
