      *>--- conformance-case
      *> id: relative-rewrite-and-start-under-use-on-i-o-85
      *> rules: [1985-SR-VIII.4.6.3-4, 1985-SR-VIII.4.7.3-3]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35, A.3-36]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.6.3 SR4: the INVALID KEY phrase must be specified
      *> in a REWRITE statement for a relative file in the dynamic
      *> access mode "for which an appropriate USE AFTER STANDARD
      *> EXCEPTION procedure is not specified." §1985:VIII.4.7.3 SR3
      *> says the same of START: "if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1." The one USE
      *> procedure is for the open mode, ON I-O, and the file is open in
      *> that mode, so neither statement needs the phrase.
      *> Record 2 is replaced, START sets the position at 2 and READ
      *> NEXT gives the new record. Record 9 does not exist: the REWRITE
      *> and the START each give the invalid key condition, status 23,
      *> and the USE procedure is executed. Control then goes to the
      *> next statement.
      *> Fails if only a USE statement that names the file excuses the
      *> missing phrase, or if the procedure is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6RUIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M6RUIO.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON I-O.
       D1-P.
           DISPLAY "USE PROCEDURE " FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE 1 TO RK.
           MOVE "OLD1" TO F1-REC.
           WRITE F1-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE 2 TO RK.
           MOVE "OLD2" TO F1-REC.
           WRITE F1-REC INVALID KEY DISPLAY "W2 INVALID".
           CLOSE F1.
           OPEN I-O F1.
           MOVE 2 TO RK.
           MOVE "NEW2" TO F1-REC.
           REWRITE F1-REC.
           DISPLAY "REWRITE OF 2 " FS.
           START F1 KEY IS EQUAL TO RK.
           DISPLAY "START AT 2 " FS.
           MOVE SPACES TO F1-REC.
           READ F1 NEXT RECORD AT END DISPLAY "NO RECORD".
           DISPLAY "READ NEXT " F1-REC.
           MOVE 9 TO RK.
           MOVE "NEW9" TO F1-REC.
           REWRITE F1-REC.
           DISPLAY "AFTER THE REWRITE OF 9".
           MOVE 9 TO RK.
           START F1 KEY IS EQUAL TO RK.
           DISPLAY "AFTER THE START AT 9".
           CLOSE F1.
           STOP RUN.
