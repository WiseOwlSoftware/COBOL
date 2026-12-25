      *>--- conformance-case
      *> id: r02_cancel_of_a_program_that_contains_an_active_program
      *> rules: [2002-GR-14.8.5.3-5, 2014-GR-14.9.5.3-5, GR-14.9.5.4-5,
      *>    GR-14.6.2.2-p4, GR-14.6.13.1.6-T13.98,
      *>    2014-GR-14.6.12.1.5-T14.73, 2002-GR-14.5.12.1.5-T14.62]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.5.3 GR5: "The program to be canceled shall not be
      *> in the active state or contain a program in the active state.
      *> If a program in the active state is explicitly or implicitly
      *> referenced in a CANCEL statement and checking for
      *> EC-PROGRAM-CANCEL-ACTIVE is enabled in both the program to be
      *> canceled and the runtime element containing the CANCEL
      *> statement, the EC-PROGRAM-CANCEL-ACTIVE exception condition is
      *> raised in the runtime element containing the CANCEL statement
      *> and the referenced program is not canceled."
      *> The main program calls OWN02CB, whose contained program
      *> OWN02CC is active when the separate program OWN02CD cancels
      *> OWN02CB. The exception procedure of OWN02CD runs and OWN02CB
      *> is not canceled: its counter, 1 before the statement, is still
      *> 1 on the return and 2 at the next call. A canceled program
      *> would be in its initial state and count 1 again. The last
      *> CANCEL, made when nothing is active, does cancel it: the
      *> EXIT PROGRAM statement has ended the active state of OWN02CB
      *> (§2023:14.6.2.2). Were it still active, the program would not
      *> be canceled and its count would go on.
       >>TURN EC-PROGRAM-CANCEL-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02CA.
       PROCEDURE DIVISION.
       M.
           CALL "OWN02CB".
           CALL "OWN02CB".
           CANCEL "OWN02CB".
           CALL "OWN02CB".
           STOP RUN.
       END PROGRAM OWN02CA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       M.
           ADD 1 TO K.
           PERFORM SHOW-K.
           CALL "OWN02CC".
           PERFORM SHOW-K.
           EXIT PROGRAM.
       SHOW-K.
           EVALUATE K
               WHEN 1 DISPLAY "COUNT ONE"
               WHEN 2 DISPLAY "COUNT TWO"
               WHEN OTHER DISPLAY "COUNT OTHER"
           END-EVALUATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02CC.
       PROCEDURE DIVISION.
       M.
           CALL "OWN02CD".
           EXIT PROGRAM.
       END PROGRAM OWN02CC.
       END PROGRAM OWN02CB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN02CD.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-CANCEL-ACTIVE.
       D1.
           DISPLAY FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           CANCEL "OWN02CB".
           DISPLAY "AFTER CANCEL".
           EXIT PROGRAM.
       END PROGRAM OWN02CD.
