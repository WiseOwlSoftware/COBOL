      *>--- conformance-case
      *> id: e85-cancel-of-indirect-container
      *> rules: [1985-GR-X.2.4.2-2, 1985-GR-X.5.3.4-4,
      *>    1985-GR-X.2.4.2-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.2.4.2 GR2: a program is in the initial state "The first
      *> time the program is called after the execution of a CANCEL
      *> statement referencing the program or a CANCEL statement
      *> referencing a program that directly or indirectly contains the
      *> program."
      *> S7DCI2 contains S7DCI3, which contains S7DCI4. S7DCI4 counts its
      *> calls: 1 and 2. After CANCEL "S7DCI2", which contains it
      *> indirectly, it is in the initial state again, 1; the next call
      *> finds the state it left, 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DCI1.
       PROCEDURE DIVISION.
       P1.
           CALL "S7DCI2".
           CALL "S7DCI2".
           CANCEL "S7DCI2".
           DISPLAY "CANCELLED".
           CALL "S7DCI2".
           CALL "S7DCI2".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DCI2.
       PROCEDURE DIVISION.
       P1.
           CALL "S7DCI3".
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DCI3.
       PROCEDURE DIVISION.
       P1.
           CALL "S7DCI4".
       P2.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DCI4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E.
           DISPLAY "INNERMOST CALL " CNT-E.
       P2.
           EXIT PROGRAM.
       END PROGRAM S7DCI4.
       END PROGRAM S7DCI3.
       END PROGRAM S7DCI2.
       END PROGRAM S7DCI1.
