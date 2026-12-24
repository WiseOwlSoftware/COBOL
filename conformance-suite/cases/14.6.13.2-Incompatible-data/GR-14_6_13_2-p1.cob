      *>--- conformance-case
      *> id: GR-14_6_13_2-p1
      *> rules: [GR-14.6.13.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.2 (GR-14.6.13.2-p1): "Incompatible data exists
      *> when the content of a sending operand is not valid only in
      *> the following cases:"
      *> With checking on and no declarative, a raise outside the
      *> listed cases would end the run before END. None of the
      *> references below is one of the cases: an edited item that is
      *> not de-edited, an alphabetic item with other characters, a
      *> numeric item seen through its group and in a class condition.
      *> Fails if one of them raises EC-DATA-INCOMPATIBLE: the
      *> following lines are missing.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ONLYL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 E PIC ZZ9.
       01 X1 REDEFINES G1 PIC X(3).
       01 G2.
          05 A PIC A(3).
       01 X2 REDEFINES G2 PIC X(3).
       01 G3.
          05 N PIC 9(3).
       01 X3 REDEFINES G3 PIC X(3).
       01 R PIC X(3).
       01 B PIC 1(3).
       PROCEDURE DIVISION.
       M-P.
           MOVE "ABC" TO X1
           MOVE E TO R
           DISPLAY "EDITED=[" R "]"
           IF E = "ABC" DISPLAY "EDITED-CMP" END-IF
           MOVE "1$2" TO X2
           MOVE A TO R
           DISPLAY "ALPHA=[" R "]"
           MOVE "Q1Z" TO X3
           MOVE G3 TO R
           DISPLAY "GROUP=[" R "]"
           IF N IS NOT NUMERIC DISPLAY "CLASS-TEST" END-IF
           MOVE "101" TO R
           MOVE R TO B
           IF B = B"101" DISPLAY "TO BOOLEAN 101"
           ELSE DISPLAY "TO BOOLEAN NOT 101" END-IF
           DISPLAY "END"
           STOP RUN.
