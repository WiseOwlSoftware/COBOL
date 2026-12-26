      *>--- conformance-case
      *> id: pb5847_cancel_implicit_close_status-use-85
      *> rules: [1985-GR-VII.4.2.4-4, 1985-GR-X.5.3.4-10]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:X.5.3.4 GR10: "an implicit CLOSE statement without any
      *> optional phrases is executed for each file in the open mode"
      *> §1985:VII.4.2.4 GR4: "The execution of the CLOSE statement
      *> causes the value of the I-O status associated with
      *> file-name-1 to be updated"
      *> The CANCEL of a program with a file left open closes it as a
      *> CLOSE would and updates its I-O status (00), also when the
      *> file belongs to a program contained in the cancelled one.
      *> V5847N closes its file itself, so the file is not in the open
      *> mode and its CANCEL executes no CLOSE for it: ZZ, moved to the
      *> I-O status item before the CANCEL, stays. A compiler that
      *> closes every file of the cancelled program shows 42 or 00.
      *> Sibling of the withdrawn pb5847_cancel_implicit_close_status_85
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GST PIC XX GLOBAL.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "V5847S".
           DISPLAY "A " GST.
           CANCEL "V5847S".
           DISPLAY "B " GST.
           CALL "V5847S".
           CANCEL "V5847S".
           CALL "V5847N".
           DISPLAY "D " GST.
           MOVE "ZZ" TO GST.
           CANCEL "V5847N".
           DISPLAY "E " GST.
           CALL "V5847C".
           DISPLAY "F " GST.
           CANCEL "V5847C".
           DISPLAY "G " GST.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "V5847A.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       PROCEDURE DIVISION.
       P-SUB.
           OPEN OUTPUT WF.
           DISPLAY "C " GST.
           MOVE "AAAA" TO WR. WRITE WR. CLOSE WF.
           OPEN INPUT WF.
           READ WF AT END DISPLAY "UNEXPECTED EOF".
           READ WF AT END CONTINUE.
           EXIT PROGRAM.
       END PROGRAM V5847S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "V5847B.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  NF.
       01  NR PIC X(4).
       PROCEDURE DIVISION.
       P-CLOSED.
           OPEN OUTPUT NF.
           CLOSE NF.
           EXIT PROGRAM.
       END PROGRAM V5847N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847C.
       PROCEDURE DIVISION.
       P-CONT.
           CALL "V5847I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V5847I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "V5847C.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(4).
       PROCEDURE DIVISION.
       P-INNER.
           OPEN OUTPUT IF1. MOVE "CCCC" TO IR. WRITE IR. CLOSE IF1.
           OPEN INPUT IF1.
           READ IF1 AT END DISPLAY "UNEXPECTED EOF".
           READ IF1 AT END CONTINUE.
           EXIT PROGRAM.
       END PROGRAM V5847I.
       END PROGRAM V5847C.
       END PROGRAM V5847M.
