      *>--- conformance-case
      *> id: cancel-executes-no-use-procedure-of-a-file-85
      *> rules: [1985-GR-X.5.3.4-10]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:X.5.3.4 GR10: "an implicit CLOSE statement without any
      *> optional phrases is executed for each file in the open mode
      *> that is associated with an internal file connector in the
      *> program named in the explicit CANCEL statement. Any USE
      *> procedures associated with any of these files are not
      *> executed."
      *> §1985:XV.3.2.4 GR2a: "After the execution of any OPEN or CLOSE
      *> statement that references file-name-1"
      *> CUSES leaves FF open and has a USE FOR DEBUGGING procedure for
      *> it, which counts its executions in the external item N. CUSEM
      *> sets N to zero after the CALL and shows it after the CANCEL: 0.
      *> The output is the same with the object time switch of the
      *> debugging facility on or off (§1985:XV.1.3.4); with it on, a
      *> compiler whose implicit CLOSE executes the procedure shows 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUSEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N EXTERNAL PIC 9.
       01  E PIC X.
       PROCEDURE DIVISION.
       P-1.
           MOVE 0 TO N.
           CALL "CUSES".
           MOVE 0 TO N.
           CANCEL "CUSES".
           MOVE N TO E.
           DISPLAY "USE EXECUTED " E.
           STOP RUN.
       END PROGRAM CUSEM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUSES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FF ASSIGN TO "CUSES.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FF.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  N EXTERNAL PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FF SECTION.
           USE FOR DEBUGGING ON FF.
       D-FF-P.
           ADD 1 TO N.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT FF.
           MOVE "KKKK" TO FR.
           WRITE FR.
           EXIT PROGRAM.
       END PROGRAM CUSES.
