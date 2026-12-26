      *>--- conformance-case
      *> id: returning_items_with_one_clause_in_both
      *> rules: [2002-SR-14.7.2.2-p2, 2014-SR-14.8.2.2-p2,
      *>    SR-14.8.3.3-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2): the receiving
      *> operand "shall have the same" BLANK WHEN ZERO, JUSTIFIED and
      *> USAGE clauses as a sending operand that is not an object
      *> reference. Each receiving item has one of them, and so has the
      *> returning item of its called program. The item gets the value:
      *> "A" at the right end, four spaces for zero, 12 in binary. Each
      *> item holds something else before the CALL.
      *> Fails if one of the clauses is refused in a returning item
      *> whatever the other item has.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETBOTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  J PIC X(4) JUSTIFIED RIGHT.
       01  B PIC 9(4) BLANK WHEN ZERO.
       01  B-X REDEFINES B PIC X(4).
       01  U PIC 9(4) USAGE COMP VALUE 7.
       01  U-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ZZZZ" TO J
           MOVE 7 TO B
           CALL "RETBOTHJ" AS NESTED RETURNING J
           DISPLAY "JUSTIFIED [" J "]"
           CALL "RETBOTHB" AS NESTED RETURNING B
           DISPLAY "BLANK [" B-X "]"
           CALL "RETBOTHU" AS NESTED RETURNING U
           MOVE U TO U-E
           DISPLAY "USAGE [" U-E "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETBOTHJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(4) JUSTIFIED RIGHT.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE "A" TO L
           GOBACK.
       END PROGRAM RETBOTHJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETBOTHB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC 9(4) BLANK WHEN ZERO.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE 0 TO L
           GOBACK.
       END PROGRAM RETBOTHB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETBOTHU.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC 9(4) USAGE COMP.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE 12 TO L
           GOBACK.
       END PROGRAM RETBOTHU.
       END PROGRAM RETBOTH.
