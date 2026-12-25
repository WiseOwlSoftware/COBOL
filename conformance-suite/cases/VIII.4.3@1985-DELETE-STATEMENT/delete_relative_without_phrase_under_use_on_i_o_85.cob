      *>--- conformance-case
      *> id: delete_relative_without_phrase_under_use_on_i_o_85
      *> rules: [1985-SR-VIII.4.3.3-2]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-36]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.3.3 SR2: "The INVALID KEY phrase must be specified
      *> for a DELETE statement which references a file which is not in
      *> sequential access mode and for which an applicable USE AFTER
      *> STANDARD EXCEPTION procedure is not specified." The procedure
      *> here names the open mode I-O and not the file. F is open in
      *> that mode at each DELETE, so the procedure applies to it
      *> (§1985:VIII.4.8.4) and neither DELETE needs the phrase. The
      *> first DELETE removes record 1 (00), the second finds no record
      *> 5, and the procedure runs with the invalid key condition, whose
      *> status begins with 2. A compiler that asks for a USE procedure
      *> with the file-name refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609DUI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m609dui.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON I-O.
       D-IO-P.
           DISPLAY "USE " FS (1:1).
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE 1 TO RK.
           MOVE "ONE1" TO F-REC.
           WRITE F-REC INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN I-O F.
           DELETE F RECORD.
           DISPLAY "FIRST " FS.
           READ F INVALID KEY DISPLAY "GONE".
           MOVE 5 TO RK.
           DELETE F RECORD.
           DISPLAY "SECOND " FS (1:1).
           CLOSE F.
           STOP RUN.
