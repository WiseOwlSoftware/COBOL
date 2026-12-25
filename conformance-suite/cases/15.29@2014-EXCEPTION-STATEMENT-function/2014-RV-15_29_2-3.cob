      *>--- conformance-case
      *> id: 2014-RV-15_29_2-3
      *> rules: [2002-RV-15.27.2-3, 2014-RV-15.29.2-3, RV-15.32.3-3, FMT-14.9.17.2,
      *>    2002-FMT-14.8.16.1, 2014-FMT-14.9.16.1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.27.2 RV3 and §2014:15.29.2 RV3: "The names of the
      *> statements are given in table 13, Procedural statements, in the
      *> column labeled 'Statement name'." §2023:15.32.3 RV3 says it of
      *> Table 12. The value has 31 characters before 2023 and 63 from
      *> it, so the program shows its first 31.
      *> Each statement below has an operand whose subscript is 7 in a
      *> table of three occurrences, so it sets EC-BOUND-SUBSCRIPT to
      *> exist. The name is that of the statement which has the operand:
      *> IF for the condition of an IF, and GO TO for a statement written
      *> without its optional word TO.
      *> The CALL names a program that is there, so its argument alone is
      *> wrong.
      *> Fails if a name is not that of the table, or is that of another
      *> statement.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13NAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STM PIC X(31).
       01 WS-T.
          05 WS-E PIC 9 OCCURS 3 TIMES INDEXED BY WX.
       01 WS-U REDEFINES WS-T.
          05 WS-F PIC X OCCURS 3 TIMES.
       01 WS-I PIC 9 VALUE 7.
       01 WS-R PIC 9 VALUE 0.
       01 WS-S PIC X(9) VALUE "AB".
       01 WS-D PIC X(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           MOVE FUNCTION EXCEPTION-STATEMENT TO STM.
           DISPLAY "[" STM "]".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE WS-E (WS-I) TO WS-R.
           ADD WS-E (WS-I) TO WS-R.
           SUBTRACT WS-E (WS-I) FROM WS-R.
           MULTIPLY WS-E (WS-I) BY WS-R.
           DIVIDE WS-E (WS-I) INTO WS-R.
           COMPUTE WS-R = WS-E (WS-I).
           IF WS-E (WS-I) = 1 CONTINUE END-IF.
           EVALUATE WS-E (WS-I) WHEN 1 CONTINUE END-EVALUATE.
           DISPLAY WS-F (WS-I).
           SET WX TO WS-E (WS-I).
           STRING WS-E (WS-I) DELIMITED BY SIZE INTO WS-D.
           UNSTRING WS-S INTO WS-E (WS-I).
           INSPECT WS-E (WS-I) REPLACING ALL "1" BY "2".
           INITIALIZE WS-E (WS-I).
           PERFORM WS-E (WS-I) TIMES CONTINUE END-PERFORM.
           CALL "T13NOP" USING WS-E (WS-I).
           GO P-A P-B DEPENDING ON WS-E (WS-I).
           DISPLAY "END".
           STOP RUN.
       P-A.
           STOP RUN.
       P-B.
           STOP RUN.
       END PROGRAM T13NAMES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13NOP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9.
       PROCEDURE DIVISION USING P.
       B-P.
           GOBACK.
       END PROGRAM T13NOP.
