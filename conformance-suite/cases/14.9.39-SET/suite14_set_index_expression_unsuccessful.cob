      *>--- conformance-case
      *> id: suite14_set_index_expression_unsuccessful
      *> rules: [2002-GR-14.8.35.3-2, 2014-GR-14.9.35.3-2,
      *>    GR-14.9.39.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR2 a 1 a: when arithmetic-expression-1 does
      *> not result in an integer "the EC-BOUND-SUBSCRIPT exception
      *> condition is set to exist", "the execution of the SET
      *> statement is unsuccessful and" "the content of the receiving
      *> operand is unchanged". §2002:14.8.35.3 GR2 evaluates the
      *> expression as a subscript, with the same result;
      *> §2023:14.9.39.4 GR2.
      *> I refers to occurrence 2 when SET I TO N / 2 is executed with
      *> N = 3. The declarative takes the exception condition and
      *> resumes; I still refers to occurrence 2. J is an index of the
      *> same table: SET J TO I places the content of I in it unchanged
      *> (GR2 a 3 a), so J refers to occurrence 2 as well.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W19E1D26.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           02  E PIC X OCCURS 5 TIMES INDEXED BY I J.
       01  N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "ABCDE" TO T
           SET J TO 5
           SET I TO 2
           SET I TO N / 2
           DISPLAY E (I)
           SET I TO (N + 1) / 2
           DISPLAY E (I)
           SET J TO I
           DISPLAY E (J)
           STOP RUN.
