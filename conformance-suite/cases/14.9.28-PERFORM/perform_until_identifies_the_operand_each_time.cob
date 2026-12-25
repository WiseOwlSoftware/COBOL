      *>--- conformance-case
      *> id: perform_until_identifies_the_operand_each_time
      *> rules: [2002-GR-14.8.27.3-9, 2014-GR-14.9.27.3-9,
      *>    GR-14.9.28.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR12, the same in §2014:14.9.27.3 GR9 and
      *> §2002:14.8.27.3 GR9: "Item identification associated with
      *> the operands specified in condition-1 or condition-2 is done
      *> each time the condition is tested."
      *> The first 9 is in the third element. WE (I) identified once,
      *> at the start, is WE (1), which is never 9; the loop then
      *> ends after the seventh element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFUNTID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W VALUE "0090900".
          02 WE PIC 9 OCCURS 7 TIMES.
       01 I PIC 99.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL WE (I) = 9
               IF I = 7 EXIT PERFORM END-IF
           END-PERFORM
           MOVE I TO E
           DISPLAY "I" E
           STOP RUN.
