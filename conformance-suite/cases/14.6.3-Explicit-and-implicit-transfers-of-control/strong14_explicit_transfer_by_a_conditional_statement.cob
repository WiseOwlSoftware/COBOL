      *>--- conformance-case
      *> id: strong14_explicit_transfer_by_a_conditional_statement
      *> rules: [GR-14.6.3-p4, 2014-GR-14.6.3-p4, 2002-GR-14.5.3-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.3 p4: "An explicit transfer of control may be
      *> caused only by the execution of a procedure branching or
      *> conditional statement." IF, EVALUATE and ADD with SIZE ERROR
      *> go to the branch their condition chooses; the MOVE between
      *> them changes nothing but its item, so the next statement after
      *> it follows. GO TO passes over SKIPPED-P. Were a branch not
      *> chosen by its condition, a WRONG line would print.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ETC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9 VALUE 1.
       01 S PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO F
           IF F = 1
               DISPLAY "WRONG IF"
           ELSE
               DISPLAY "ELSE OF THE IF"
           END-IF
           EVALUATE F
               WHEN 1 DISPLAY "WRONG WHEN 1"
               WHEN 2 DISPLAY "WHEN 2"
               WHEN OTHER DISPLAY "WRONG WHEN OTHER"
           END-EVALUATE
           ADD F TO S
               ON SIZE ERROR DISPLAY "WRONG SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "9 HAS ROOM"
           END-ADD
           ADD F TO S
               ON SIZE ERROR DISPLAY "11 HAS NO ROOM"
               NOT ON SIZE ERROR DISPLAY "WRONG NO SIZE ERROR"
           END-ADD
           GO TO LAST-P.
       SKIPPED-P.
           DISPLAY "WRONG PARAGRAPH".
       LAST-P.
           DISPLAY "LAST"
           STOP RUN.
