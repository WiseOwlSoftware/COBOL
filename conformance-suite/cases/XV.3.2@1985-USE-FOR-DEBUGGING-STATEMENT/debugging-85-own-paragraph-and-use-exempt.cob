      *>--- conformance-case
      *> id: debugging-85-own-paragraph-and-use-exempt
      *> rules: [1985-SR-XV.3.2.3-4, 1985-SR-XV.3.2.3-5]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR4: "Except for the USE FOR DEBUGGING statement
      *> itself, statements appearing within a given debugging section
      *> may reference procedure-names defined within a different USE
      *> procedure only with a PERFORM statement." Two references the
      *> rule allows:
      *>   the GO TO of D1 names a paragraph of D1 itself, no different
      *>     USE procedure;
      *>   the USE FOR DEBUGGING statement of D1 names E1-PARA, a
      *>     paragraph of the error procedure E1.
      *> A compiler that refuses every GO TO of a debugging section, or
      *> that applies the rule to the USE statement, refuses the
      *> program. No error arises, so no section of the declaratives
      *> is executed, whatever the switch for debugging is.
      *> SR5 keeps "Procedure-names defined within debugging sections"
      *> out of the USE statement: E1-PARA is a name of the
      *> declaratives, and of no debugging section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGOWNP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGOWNP.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON E1-PARA.
       D1-PARA.
           GO TO D1-END.
       D1-MID.
           CONTINUE.
       D1-END.
           EXIT.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       E1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           OPEN OUTPUT F1.
           CLOSE F1.
           DISPLAY "DONE".
           STOP RUN.
