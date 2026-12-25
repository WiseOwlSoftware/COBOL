      *>--- conformance-case
      *> id: strong14_incompatible_content_in_validate_and_class_condition
      *> rules: [GR-14.6.13.2-1, GR-14.6.13.2-2,
      *>    2014-GR-14.6.12.2-1, 2014-GR-14.6.12.2-2,
      *>    2002-GR-14.5.12.2-1, GR-14.6.13.1.6-T13.21,
      *>    2002-GR-14.5.12.1.5-T14.14, 2014-GR-14.6.12.1.5-T14.17]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.2 GR1, GR2: EC-DATA-INCOMPATIBLE is set to exist
      *> when the content of a boolean or a numeric sending item is not
      *> valid, except when "a sending item is referenced in a class
      *> condition, or ... processed in a VALIDATE statement"; it is
      *> set to exist "for a class condition and a VALIDATE statement
      *> when invalid data is detected during item identification". B
      *> and N hold letters. The class condition and VALIDATE of the
      *> items run no procedure; the MOVE of each runs it, which shows
      *> that the check is on. The subscript S of the last two
      *> statements holds a question mark, so they run it too. RAISED
      *> after a line of the first four shows a missing exception to
      *> the rule; no RAISED after the last four shows a check left
      *> out.
      *> NN is a numeric item of usage national. Its content holds the
      *> letter Z: the class condition of it runs no procedure, and its
      *> MOVE does.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23IVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(3) USAGE DISPLAY.
       01 BX REDEFINES B PIC X(3).
       01 N PIC 9(3).
       01 NX REDEFINES N PIC X(3).
       01 NN PIC 9(3) USAGE NATIONAL.
       01 NNX REDEFINES NN PIC N(3) USAGE NATIONAL.
       01 T.
          05 V PIC 9 OCCURS 3 TIMES VALUE 1.
       01 SX PIC X.
       01 S REDEFINES SX PIC 9.
       01 B-TO PIC 1(3) USAGE DISPLAY.
       01 N-TO PIC 9(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D-1-P.
           DISPLAY "  RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "ZZZ" TO BX
           MOVE "ZZZ" TO NX
           MOVE "?" TO SX
           DISPLAY "CLASS OF B"
           IF B IS BOOLEAN DISPLAY "  BOOLEAN"
           ELSE DISPLAY "  NOT" END-IF
           DISPLAY "CLASS OF N"
           IF N IS NUMERIC DISPLAY "  NUMERIC"
           ELSE DISPLAY "  NOT" END-IF
           DISPLAY "VALIDATE B"
           VALIDATE B
           DISPLAY "VALIDATE N"
           VALIDATE N
           DISPLAY "MOVE B"
           MOVE B TO B-TO
           DISPLAY "MOVE N"
           MOVE N TO N-TO
           MOVE N"1Z1" TO NNX
           DISPLAY "CLASS OF NN"
           IF NN IS NUMERIC DISPLAY "  NUMERIC"
           ELSE DISPLAY "  NOT" END-IF
           DISPLAY "MOVE NN"
           MOVE NN TO N-TO
           DISPLAY "CLASS OF V (S)"
           IF V (S) IS NUMERIC DISPLAY "  NUMERIC"
           ELSE DISPLAY "  NOT" END-IF
           DISPLAY "VALIDATE V (S)"
           VALIDATE V (S)
           DISPLAY "END"
           STOP RUN.
