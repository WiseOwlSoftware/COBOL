*>--- conformance-case
*> id: pb3237_delete_file_handled_warning_by_use_declarative_skips_not_on_exception
*> rules: [GR-14.9.10.4-14, GR-14.9.10.4-21, GR-14.6.13.1.4-3, GR-9.1.13.1-p5,
*>    GR-14.6.13.1.1-p4, GR-14.6.13.1.4-p1, FMT-14.9.10.2]
*> accept: {from: 2023}
*> requires: [A.3-31]
*> source-format: free
*>---
      *> PB3237, PB7904 - ISO 14.9.10.4 GR14: DELETE FILE of an absent file is SUCCESSFUL and sets
      *>   '05' (EC-I-O-WARNING, 9.1.13.1). That checking is on and a USE declarative names it.
      *> Leg 1, no ON EXCEPTION phrase: 14.6.13.1.4 3): the USE declarative runs and "If a
      *>   conditional phrase with a NOT phrase is specified in the interrupted statement, the
      *>   imperative-statement in that phrase is not executed." So the declarative line and the
      *>   line after the statement, never the NOT ON EXCEPTION line.
      *> Leg 2, an ON EXCEPTION phrase written: 9.1.13.1: "If the statement is a DELETE FILE
      *>   statement with the ON EXCEPTION phrase specified, then the only exception processing
      *>   statements to be executed are those specified within the ON EXCEPTION phrase." The
      *>   declarative does not run, nothing interrupts the statement, and 14.9.10.4 GR21 b)
      *>   transfers control to NOT ON EXCEPTION and ignores ON EXCEPTION.
      *>   cite.py: OK 14.6.13.1.4 3); OK 14.9.10.4 14); OK 14.9.10.4 21); OK 9.1.13.1
       >>TURN EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3237A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "pb3237a-absent.dat"
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
       H-P.
           DISPLAY "DECLARATIVE RAN FS=" FS1.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DELETE FILE F1
               NOT ON EXCEPTION DISPLAY "LEG 1 NOT ON EXCEPTION"
           END-DELETE
           DISPLAY "AFTER LEG 1 FS=" FS1
           MOVE SPACES TO FS1
           DELETE FILE F1
               ON EXCEPTION DISPLAY "ON EXCEPTION"
               NOT ON EXCEPTION DISPLAY "NOT ON EXCEPTION RAN FS=" FS1
           END-DELETE
           DISPLAY "AFTER LEG 2 FS=" FS1
           STOP RUN.
