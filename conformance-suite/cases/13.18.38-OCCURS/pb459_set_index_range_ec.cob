*>--- conformance-case
*> id: pb459_set_index_range_ec
*> rules: [GR-13.18.38.4-2, GR-14.9.39.4-2, GR-14.9.39.4-4, DOC-A.1-128]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB459 - the 2002 leg of SET ... UP BY past the table: in 2002 the SET amount guard is
      *> the subscript check, not the index range.
      *>
      *> §2002:14.8.35.3 GR3b: if the occurrence number of index-name-3 incremented by the
      *> arithmetic-expression-2 value is a valid subscript (§2002:8.4.1.2.3 GR2: 1 through the OCCURS
      *> maximum, here 5) the index refers to that element; "otherwise the EC-BOUND-SUBSCRIPT exception
      *> condition is set to exist, the execution of the SET statement is unsuccessful, and the content
      *> of the receiving operand is unchanged". No out-of-range index value is ever created, so the
      *> EC-RANGE-INDEX of §2002:13.16.36.3 GR2 ("If the execution of one of these statements creates a
      *> value for the index that is outside the range of the values allowed by the implementor") is
      *> not set, although its checking is on too and the same declarative would show it.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> RANGE=      SET IX TO 1, then UP BY 9223372036854775800 gives occurrence 9223372036854775801,
      *>             not a valid subscript: EC-BOUND-SUBSCRIPT (Fatal), checking is on, the declarative
      *>             runs and RESUME AT NEXT STATEMENT continues; IX stays at occurrence 1. UP BY 100
      *>             gives occurrence 101: the same again. FUNCTION EXCEPTION-STATUS returns "A
      *>             31-character, left-justified, alphanumeric character string" (§2002:15.28.2 RV1).
      *> AFTER=      SET N TO IX stores the occurrence number (§2002:14.8.35.3 GR2c) => 01.
      *>
      *>   RANGE=EC-BOUND-SUBSCRIPT
      *>   RANGE=EC-BOUND-SUBSCRIPT
      *>   AFTER=01
      *> (each status line padded to 31 characters)
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB459SETIX02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9(2) OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 9(2).
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HRANGE SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT EC-RANGE-INDEX.
       HRANGE-P.
           DISPLAY "RANGE=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET IX TO 1.
           SET IX UP BY 9223372036854775800.
           SET IX UP BY 100.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY "AFTER=" N-E.
           STOP RUN.
