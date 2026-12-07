      *>--- conformance-case
      *> id: pb5847_initial_exit_implicit_close_status-use-85
      *> rules: [1985-GR-VII.4.2.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:X.5.4.4 GR3: "is equivalent also to executing a CANCEL
      *> statement referencing that program"
      *> §1985:VII.4.2.4 GR4: "The execution of the CLOSE statement
      *> causes the value of the I-O status associated with
      *> file-name-1 to be updated"
      *> The EXIT PROGRAM of an INITIAL program closes the files it
      *> left open as a CLOSE would and updates their I-O status
      *> (00).
      *> Sibling of the withdrawn
      *> pb5847_initial_exit_implicit_close_status_85 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U5847X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GST PIC XX GLOBAL.
       01  OP  PIC X GLOBAL.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE "R" TO OP.
           CALL "U5847Y".
           DISPLAY "A " GST.
           CALL "U5847Y".
           DISPLAY "A " GST.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. U5847Y IS INITIAL PROGRAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT YF ASSIGN TO "U5847Y.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  YF.
       01  YR PIC X(4).
       PROCEDURE DIVISION.
       P-INIT.
           OPEN OUTPUT YF.
           IF OP = "N"
               CLOSE YF
               CLOSE YF
               GO TO P-EXIT.
           DISPLAY "O " GST.
           MOVE "YYYY" TO YR. WRITE YR. CLOSE YF.
           OPEN INPUT YF.
           READ YF AT END DISPLAY "UNEXPECTED EOF".
           READ YF AT END DISPLAY "S " GST.
       P-EXIT.
           EXIT PROGRAM.
       END PROGRAM U5847Y.
       END PROGRAM U5847X.
