      *>--- conformance-case
      *> id: pb7033_cancel_forms_85
      *> rules: [1985-SR-X.5.3.3-1, 1985-SR-X.5.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.3.3 SR1: "Literal-1 must be a nonnumeric literal":
      *> steps 3 and 9 name PB7033-CB and PB7033-CC by literals. SR2:
      *> "Identifier-1 must reference an alphanumeric data item": steps
      *> 6
      *> and 9 name PB7033-CB by PN, PIC X(9). The format of
      *> §1985:X.5.3.2 repeats the operand, and step 9 writes a literal
      *> and an identifier in one statement.
      *> §1985:X.5.3.4 GR2: "If the program referenced by a successfully
      *> executed explicit or implicit CANCEL statement in a run unit is
      *> subsequently called in that run unit, that program is in its
      *> initial state": the counter of PB7033-CB restarts at 1 after
      *> each CANCEL of it. GR8: "No action is taken when an explicit or
      *> implicit CANCEL statement is executed naming a program that has
      *> not been called in this run unit": PB7033-CC is never called,
      *> and
      *> control passes to the next statement.
      *> The legs fail if a CANCEL form is refused, a cancelled program
      *> keeps its counter (a line reads "CB 3"), or CANCEL of the
      *> uncalled program stops the run or prevents the cancelling of
      *> the
      *> other operand of step 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PN PIC X(9) VALUE "PB7033-CB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7033-CB".
           CALL "PB7033-CB".
           CANCEL "PB7033-CB".
           CALL "PB7033-CB".
           CALL PN.
           CANCEL PN.
           CALL "PB7033-CB".
           CALL "PB7033-CB".
           CANCEL "PB7033-CC" PN.
           DISPLAY "CANCELLED".
           CALL "PB7033-CB".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-A PIC X.
       PROCEDURE DIVISION.
       CB-PARA.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-A.
           DISPLAY "CB " CNT-A.
           EXIT PROGRAM.
       END PROGRAM PB7033-CB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-CC.
       PROCEDURE DIVISION.
       CC-PARA.
           DISPLAY "CC CALLED".
           EXIT PROGRAM.
       END PROGRAM PB7033-CC.
       END PROGRAM PB7033-CA.
