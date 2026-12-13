      *>--- conformance-case
      *> id: pb7033_program_id_forms_85
      *> rules: [1985-SR-X.3.1.3-1, 1985-SR-X.3.1.3-2, 1985-SR-X.2.3.2-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.3.1.3 SR1: the program-name "must conform to the rules
      *> for formation of a user-defined word". SR2: "A program
      *> contained within another program must not be assigned the same
      *> name as that of any other program contained within the
      *> separately compiled program which contains this program": the
      *> three contained programs below have three different names. The
      *> format of §1985:X.3.1.2 writes IS optional before the COMMON or
      *> INITIAL clause: PB7033-C1 omits IS, PB7033-I1 writes it.
      *> §1985:X.2.3.2 SR1: "End-program-header must be present if" the
      *> source program contains or is contained within another; every
      *> program below has one.
      *> §1985:X.3.1.4 GR3: "When an initial program is called, it and
      *> any programs contained within it are placed in their initial
      *> state", so the counter of PB7033-I1 restarts on each call,
      *> while that of PB7033-C1 is not reset between calls: the C1
      *> lines count 1 then 2, the I1 lines 1 then 1.
      *> The legs fail if a clause form is refused, or the attribute of
      *> either program is not honored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-P1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7033-C1".
           CALL "PB7033-C1".
           CALL "PB7033-I1".
           CALL "PB7033-I1".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-C1 COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-A PIC X.
       PROCEDURE DIVISION.
       C1-PARA.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-A.
           DISPLAY "C1 " CNT-A.
           EXIT PROGRAM.
       END PROGRAM PB7033-C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-I1 IS INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-A PIC X.
       PROCEDURE DIVISION.
       I1-PARA.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-A.
           DISPLAY "I1 " CNT-A.
           EXIT PROGRAM.
       END PROGRAM PB7033-I1.
       END PROGRAM PB7033-P1.
