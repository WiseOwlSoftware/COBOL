      *>--- conformance-case
      *> id: element_active_while_any_instance_is
      *> rules: [GR-14.6.2.2-p1, 2014-GR-14.6.2.1.1-p1,
      *>    2002-GR-14.5.2.1.1-p1, GR-14.6.13.1.6-T13.98,
      *>    2014-GR-14.6.12.1.5-T14.73, 2002-GR-14.5.12.1.5-T14.62,
      *>    2014-GR-14.6.12.1.5-T14.75, 2002-GR-14.5.12.1.5-T14.64]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:14.6.2.2 p1 (GR-14.6.2.2-p1): "A
      *> function, method, or program may be activated recursively.
      *> Therefore, several instances of a function, method, or program
      *> may be active at once. When a rule indicates that the active
      *> state of a runtime element is tested, it is in the active state
      *> if any instance of the element is active."
      *> An inner instance of a recursive or contained program ends, by
      *> GOBACK or GOBACK RAISING, or an activation fails; the element
      *> is still active while another instance is, so CANCEL of it
      *> raises and its state stays.
       >>TURN EC-PROGRAM EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACTC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM EC-USER.
       E-P.
           DISPLAY "MAIN EC " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-S SECTION.
       M-P.
           CALL "CONT".
           CALL "CONT".
           DISPLAY "CANCEL CONT".
           CANCEL "CONT".
           CALL "CONT".
           DISPLAY "NONREC".
           CALL "NRA".
           CANCEL "NRA".
           CALL "NRA".
           STOP RUN.
       END PROGRAM ACTC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONT RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 D PIC 9 VALUE 0.
       01 NE PIC X.
       01 DX PIC X.
       PROCEDURE DIVISION RAISING EC-USER-X.
       DECLARATIVES.
       E-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER.
       E-P.
           DISPLAY "CONT EC".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-S SECTION.
       P1.
           ADD 1 TO N D
           MOVE N TO NE
           MOVE D TO DX
           DISPLAY "CONT N=" NE " D=" DX
           IF D = 1
               CALL "CONT"
               CALL "INN"
               MOVE 0 TO D
               GOBACK
           END-IF
           GOBACK RAISING EXCEPTION EC-USER-X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       01 KE PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO K
           MOVE K TO KE
           DISPLAY "INN K=" KE
           CALL "CANC2".
       END PROGRAM INN.
       END PROGRAM CONT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANC2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM.
       E-P.
           DISPLAY "CANC2 " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-S SECTION.
       P1.
           CANCEL "CONT".
       END PROGRAM CANC2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NRA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 NE PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N
           MOVE N TO NE
           DISPLAY "NRA N=" NE
           CALL "NRB"
           DISPLAY "NRA AFTER".
       END PROGRAM NRA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NRB.
       PROCEDURE DIVISION.
       P1.
           CALL "NRA" ON EXCEPTION
               DISPLAY "REFUSED " FUNCTION EXCEPTION-STATUS
           END-CALL.
       END PROGRAM NRB.
