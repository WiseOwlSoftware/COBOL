      *>--- conformance-case
      *> id: pb7028_variable_in_arithmetic_85
      *> rules: [1985-GR-III.2-p323]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:III.2 p323 (cite.py: OK): "Variable. A
      *> data item whose value may be changed by execution of the object
      *> program. A variable used in an arithmetic-expression must be a
      *> numeric elementary item."
      *> The legal form: V1 and V2 are numeric elementary items (an
      *> unsigned and a signed one) used as variables of an
      *> arithmetic-expression, and ADD changes the value of V1 during
      *> the run.
      *> Derivation: V1 5, V2 7, so R1 = 5 * 2 + 7 = 17. ADD 1 TO V1 makes
      *> V1 6, so R2 = 6 * 2 + 7 = 19. With V2 changed to -3 by MOVE, R3 =
      *> 6 * 2 - 3 = 9. The edited receiver ZZ9 shows 17 as " 17", 19 as
      *> " 19" and 9 as "  9".
      *> How it can fail: a compiler that reads a variable once at
      *> translation time, or refuses a signed elementary item as an
      *> operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028VAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V1     PIC 999 VALUE 5.
       01  V2     PIC S99 VALUE 7.
       01  R      PIC S999.
       01  R-E    PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = V1 * 2 + V2.
           MOVE R TO R-E.
           DISPLAY "R1 " R-E.
           ADD 1 TO V1.
           COMPUTE R = V1 * 2 + V2.
           MOVE R TO R-E.
           DISPLAY "R2 " R-E.
           MOVE -3 TO V2.
           COMPUTE R = V1 * 2 + V2.
           MOVE R TO R-E.
           DISPLAY "R3 " R-E.
           STOP RUN.
