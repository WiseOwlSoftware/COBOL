      *>--- conformance-case
      *> id: r02_cancel_of_a_program_not_called_does_nothing
      *> rules: [2002-GR-14.8.5.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.5.3 GR7: "No action is taken when a CANCEL
      *> statement is executed referencing a program that has not been
      *> called in this run unit or has been called and is at present
      *> canceled. Control is transferred to the next executable
      *> statement following the explicit CANCEL statement."
      *> The first CANCEL names a program not yet called and the last
      *> two one that is canceled already. Each is followed by the next
      *> statement with no exception. The external item, which GR8 says
      *> a CANCEL does not change, counts the calls; the counter of the
      *> program itself starts again after the one CANCEL that acts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OWN02NX PIC 9 EXTERNAL.
       PROCEDURE DIVISION.
       M.
           MOVE 0 TO OWN02NX.
           CANCEL "OWN02NB".
           DISPLAY "NOT CALLED YET".
           CALL "OWN02NB".
           CALL "OWN02NB".
           CANCEL "OWN02NB".
           CANCEL "OWN02NB".
           DISPLAY "CANCELED TWICE".
           CANCEL "OWN02NB".
           CALL "OWN02NB".
           IF OWN02NX = 3 DISPLAY "THREE CALLS".
           STOP RUN.
       END PROGRAM OWN02NA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OWN02NX PIC 9 EXTERNAL.
       01  K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       M.
           ADD 1 TO K OWN02NX.
           IF K = 1 DISPLAY "INITIAL STATE"
           ELSE DISPLAY "LAST-USED STATE".
           EXIT PROGRAM.
       END PROGRAM OWN02NB.
