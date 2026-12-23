      *>--- conformance-case
      *> id: pb8125_typed_function_pointer_table_element
      *> rules: [GR-14.8.2.3.2-4, 2014-GR-8.5.3-p6,
      *>    2014-SR-14.8.1.2.1-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8125. ISO 14.8.2.3.2 (2014 14.8.1.2.1): "If either
      *> is a restricted pointer, both shall be restricted and of the
      *> same type", and 8.5.3.1 (2014 8.5.3) compares the two type
      *> declarations FT, which are equivalent; the OCCURS clause of
      *> P is in neither. So P(1) and P(3) are of the type of the
      *> formal parameter. The function gives 3 for a NULL pointer
      *> and 2 for any other.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8125FA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION PB8125FA.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8125FN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8125FA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FT TYPEDEF USAGE FUNCTION-POINTER TO PB8125FA.
       LINKAGE SECTION.
       01 L-P TYPE FT.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           IF L-P = NULL MOVE 3 TO L-N ELSE MOVE 2 TO L-N END-IF
           GOBACK.
       END FUNCTION PB8125FN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8125TF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8125FA
           FUNCTION PB8125FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FT TYPEDEF USAGE FUNCTION-POINTER TO PB8125FA.
       01 T TYPEDEF STRONG.
          05 P TYPE FT OCCURS 3.
       01 G TYPE T.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-1.
           SET P(1) P(2) P(3) TO NULL
           SET P(3) TO ADDRESS OF FUNCTION PB8125FA
           MOVE PB8125FN(P(1)) TO N
           DISPLAY "F1=" N
           MOVE PB8125FN(P(3)) TO N
           DISPLAY "F3=" N
           STOP RUN.
       END PROGRAM PB8125TF.
