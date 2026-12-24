      *>--- conformance-case
      *> id: pb7983_call_bit_expression_no_integer
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. §2002:14.8.4.2 SR6 and §2014:14.9.4.2 SR6 ask
      *> of the subscript of a bit argument its operands and its
      *> operators, not its value, so V (7 / 2) and V (2 - 2) are legal
      *> source. The subscript's own rule judges the value: one that is
      *> no integer, or no occurrence number of the table, sets
      *> EC-BOUND-SUBSCRIPT and the program is not called.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D1P.
           DISPLAY "SUBSCRIPT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MAIN.
           CALL "PB7983BS" USING V (7 / 2).
           CALL "PB7983BS" USING V (2 - 2).
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB7983B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983BS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
           DISPLAY L.
           MOVE B"00001111" TO L.
           GOBACK.
       END PROGRAM PB7983BS.
