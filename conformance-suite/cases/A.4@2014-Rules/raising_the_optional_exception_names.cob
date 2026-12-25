      *>--- conformance-case
      *> id: raising_the_optional_exception_names
      *> rules: [2014-DOC-A.4.3-1]
      *> accept: [2014]
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if one of the four names is refused in the RAISING phrase
      *> of GOBACK or EXIT, or if the caller does not have the
      *> condition.
      *> §2014:A.4.3 item 1: "EC-BOUND-OVERFLOW, EC-BOUND-SET,
      *> EC-BOUND-TABLE-LIMIT, and EC-FLOW-SEARCH exception conditions
      *> in the RAISING phrase of the EXIT and GOBACK statements".
      *> §2014:14.9.13.3 GR3: the condition named "is raised in the
      *> activating runtime element if checking for that exception
      *> condition is enabled" there, and its declarative shows the
      *> name.
       >>TURN EC-BOUND-OVERFLOW EC-BOUND-SET CHECKING ON
       >>TURN EC-BOUND-TABLE-LIMIT EC-FLOW-SEARCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISOPT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND EC-FLOW.
       U-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           CALL "RAISOPT1"
           CALL "RAISOPT2"
           CALL "RAISOPT3"
           CALL "RAISOPT4"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM RAISOPT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISOPT1.
       PROCEDURE DIVISION.
       P1.
           GOBACK RAISING EXCEPTION EC-BOUND-SET.
       END PROGRAM RAISOPT1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISOPT2.
       PROCEDURE DIVISION.
       P1.
           EXIT PROGRAM RAISING EXCEPTION EC-FLOW-SEARCH.
       END PROGRAM RAISOPT2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISOPT3.
       PROCEDURE DIVISION.
       P1.
           EXIT PROGRAM RAISING EXCEPTION EC-BOUND-OVERFLOW.
       END PROGRAM RAISOPT3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISOPT4.
       PROCEDURE DIVISION.
       P1.
           GOBACK RAISING EXCEPTION EC-BOUND-TABLE-LIMIT.
       END PROGRAM RAISOPT4.
