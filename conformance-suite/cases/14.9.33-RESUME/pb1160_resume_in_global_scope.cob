*>--- conformance-case
*> id: pb1160_resume_in_global_scope
*> rules: [GR-14.9.33.4-1, 2002-GR-14.8.31.3-1, 2014-GR-14.9.31.3-1,
*>    2002-SR-14.8.31.2-2, 2014-SR-14.9.31.2-2, SR-14.9.33.3-2]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*>---
      *> §2023:14.9.33.4 GR1: "If the RESUME statement is executed within the
      *>   scope of execution of a global declarative, it is the
      *>   equivalent of the execution of a CONTINUE statement."
      *> §2023:14.9.49.3 SR4: "Procedure-names within a declarative section
      *>   may be referenced in a different declarative section or in a
      *>   nondeclarative procedure only with a PERFORM statement." So
      *>   the GLOBAL declarative G may PERFORM the local declarative D,
      *>   and D's RESUME is then executed within G's scope.
      *>
      *> DERIVATION. F has no record. Each READ after an OPEN is at end
      *> (status 10, not a fatal one) and runs the GLOBAL declarative G,
      *> which performs D, and D executes a RESUME. Within G's scope the
      *> RESUME is a CONTINUE, so D falls through to D-AFTER-RESUME, G to
      *> G-END, and control goes to the statement after the READ.
      *>   ARM-N: RESUME AT NEXT STATEMENT  (GR2 would skip the rest of D)
      *>   ARM-P: RESUME AT M2              (GR3 would be a GO TO M2:
      *>                                      M2-JUMPED must never print)
      *>   ARM-C: the READ is in a CONTAINED program, and D executes
      *>          RESUME AT M2 again; the contained program goes on after
      *>          its READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1160GR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1160.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F IS GLOBAL.
       01 FREC PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX GLOBAL.
       01 WS-MODE PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       G SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       G1.
           DISPLAY "G-START"
           PERFORM D
           DISPLAY "G-END".
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D1.
           DISPLAY "D-START"
           IF WS-MODE = "N"
               RESUME AT NEXT STATEMENT
           ELSE
               RESUME AT M2
           END-IF
           DISPLAY "D-AFTER-RESUME".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F
           CLOSE F
           DISPLAY "ARM-N"
           OPEN INPUT F
           READ F
           DISPLAY "MAIN-AFTER-READ " FS
           CLOSE F
           MOVE "P" TO WS-MODE
           DISPLAY "ARM-P"
           OPEN INPUT F
           READ F
           DISPLAY "MAIN-AFTER-READ " FS
           CLOSE F
           DISPLAY "ARM-C"
           OPEN INPUT F
           CALL "PB1160IN"
           DISPLAY "MAIN-END"
           CLOSE F
           STOP RUN.
       M2.
           DISPLAY "M2-JUMPED"
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1160IN.
       PROCEDURE DIVISION.
       I1.
           READ F
           DISPLAY "INNER-AFTER-READ " FS
           GOBACK.
       END PROGRAM PB1160IN.
       END PROGRAM PB1160GR.
