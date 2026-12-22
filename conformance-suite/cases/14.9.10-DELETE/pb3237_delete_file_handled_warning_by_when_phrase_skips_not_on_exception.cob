*>--- conformance-case
*> id: pb3237_delete_file_handled_warning_by_when_phrase_skips_not_on_exception
*> rules: [GR-14.9.10.4-14, GR-14.9.10.4-21, GR-14.6.13.1.4-2, GR-9.1.13.1-p5]
*> accept: {from: 2023}
*> requires: [A.3-31]
*> source-format: free
*>---
      *> PB3237, PB7904 - ISO 14.9.10.4 GR14: DELETE FILE of an absent file is SUCCESSFUL and sets
      *>   '05' (EC-I-O-WARNING, 9.1.13.1), inside a PERFORM with WHEN EC-I-O-WARNING.
      *> Leg 1, no ON EXCEPTION phrase: 14.6.13.1.4 2): the WHEN runs, the PERFORM body continues
      *>   (IN-BODY), and "If a conditional phrase with a NOT phrase is specified in the
      *>   interrupted statement, the imperative-statement in that phrase is also not executed."
      *> Leg 2, an ON EXCEPTION phrase written: 9.1.13.1: "If the statement is a DELETE FILE
      *>   statement with the ON EXCEPTION phrase specified, then the only exception processing
      *>   statements to be executed are those specified within the ON EXCEPTION phrase." The WHEN
      *>   does not run and 14.9.10.4 GR21 b) transfers control to NOT ON EXCEPTION.
      *>   cite.py: OK 14.6.13.1.4 2); OK 14.9.10.4 14); OK 14.9.10.4 21); OK 9.1.13.1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3237B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "pb3237b-absent.dat"
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               DELETE FILE F1
                   NOT ON EXCEPTION DISPLAY "LEG 1 NOT ON EXCEPTION"
               END-DELETE
               DISPLAY "IN-BODY 1"
           WHEN EC-I-O-WARNING
               DISPLAY "WHEN " FS1
           END-PERFORM
           MOVE SPACES TO FS1
           PERFORM
               DELETE FILE F1
                   ON EXCEPTION DISPLAY "ON EXCEPTION"
                   NOT ON EXCEPTION DISPLAY "NOT ON EXCEPTION RAN FS=" FS1
               END-DELETE
               DISPLAY "IN-BODY 2"
           WHEN EC-I-O-WARNING
               DISPLAY "WHEN " FS1
           END-PERFORM
           DISPLAY "AFTER DELETE FS=" FS1
           STOP RUN.
