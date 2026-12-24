      *>--- conformance-case
      *> id: pb7741_returned_value_is_a_native_operand
      *> rules: [2002-GR-8.8.1.3-p1, 2002-GR-8.4.2.2.3-1,
      *>     2014-GR-8.8.1.3-p1, 2014-GR-8.4.2.2.3-1,
      *>    2014-GR-8.8.4.1.1.3-p3]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-4, 2002-B.3-5, 2014-A.3-10, 2014-A.3-16, 2014-A.4.2]
      *> source-format: fixed
      *>---
      *> kb/Work PB7741 - under ARITHMETIC IS STANDARD, "When a data
      *> item described with a usage of binary-char, ... binary-long,
      *> ... float-long, ... is an operand in an arithmetic
      *> expression, an arithmetic statement, ... the techniques used
      *> shall be those specified for native arithmetic" (2002 and
      *> 2014, 8.8.1.3). A user-defined function's function-identifier
      *> references a temporary data item whose description is that of
      *> the item in the RETURNING phrase (8.4.2.2.3 GR1), an inline
      *> method invocation one with the description of the method's
      *> RETURNING item (8.4.2.4.3 GR1), and an object property the
      *> property's value. So each statement gives over them what it
      *> gives over an item of the same usage and value: SAME.
      *>
      *> The last legs are the control. A PIC 99 value is no native
      *> operand, and an argument is an operand of the activation, a
      *> subscript of the reference: 20 / 3 * 3 is 19.99...98 in the
      *> 32 digits of a standard intermediate data item, and compares
      *> in 31 digits (8.8.1.3.1.3), equal to 20.
      *>
      *> An intrinsic function written without the word FUNCTION
      *> (8.4.2.2.2 SR2) is the same function: SAME.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FTEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE FLOAT-LONG.
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE 0.1 TO R
           GOBACK.
       END FUNCTION FTEN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE BINARY-LONG.
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE 20 TO R
           GOBACK.
       END FUNCTION BTWO.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F USAGE FLOAT-LONG.
       01 R PIC 99.
       PROCEDURE DIVISION USING F RETURNING R.
       MAIN-P.
           MOVE 20 TO R
           GOBACK.
       END FUNCTION DTWO.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7741C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BPROP USAGE BINARY-LONG VALUE 20 PROPERTY.
       01 FPROP USAGE FLOAT-LONG VALUE 0.1 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. GETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE BINARY-LONG.
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE 20 TO R
           GOBACK.
       END METHOD GETB.
       METHOD-ID. GETF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE FLOAT-LONG.
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE 0.1 TO R
           GOBACK.
       END METHOD GETF.
       END OBJECT.
       END CLASS PB7741C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7741A.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FTEN
           FUNCTION BTWO
           FUNCTION DTWO
           FUNCTION SQRT INTRINSIC
           PROPERTY BPROP
           PROPERTY FPROP
           CLASS PB7741C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL USAGE FLOAT-LONG.
       01 BL USAGE BINARY-LONG VALUE 20.
       01 O USAGE OBJECT REFERENCE PB7741C.
       01 R1 PIC 9V9(25).
       01 R2 PIC 9V9(25).
       01 A1 PIC X.
       01 A2 PIC X.
       01 G.
          05 E PIC 99 OCCURS 3 VALUE 20.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0.1 TO FL
           INVOKE PB7741C "NEW" RETURNING O.
       PRODUCT-P.
           COMPUTE R1 = FL * 3
           COMPUTE R2 = FUNCTION FTEN * 3
           DISPLAY "COMPUTE FUNCTION   " WITH NO ADVANCING
           PERFORM COMPARE-P
           COMPUTE R2 = FTEN * 3
           DISPLAY "COMPUTE NO WORD    " WITH NO ADVANCING
           PERFORM COMPARE-P
           COMPUTE R2 = O :: "GETF" * 3
           DISPLAY "COMPUTE INLINE     " WITH NO ADVANCING
           PERFORM COMPARE-P
           COMPUTE R2 = FPROP OF O * 3
           DISPLAY "COMPUTE PROPERTY   " WITH NO ADVANCING
           PERFORM COMPARE-P
           ADD FL 0.2 GIVING R1
           ADD FTEN 0.2 GIVING R2
           DISPLAY "ADD FUNCTION       " WITH NO ADVANCING
           PERFORM COMPARE-P.
       RELATION-P.
           MOVE "N" TO A1
           IF FL + 0 = 0.1 MOVE "Y" TO A1.
           MOVE "N" TO A2
           IF FUNCTION FTEN + 0 = 0.1 MOVE "Y" TO A2.
           DISPLAY "SUM FUNCTION       " WITH NO ADVANCING
           PERFORM ANSWER-P
           MOVE "N" TO A2
           IF O :: "GETF" + 0 = 0.1 MOVE "Y" TO A2.
           DISPLAY "SUM INLINE         " WITH NO ADVANCING
           PERFORM ANSWER-P
           MOVE "N" TO A1
           IF BL / 3 * 3 = 20 MOVE "Y" TO A1.
           MOVE "N" TO A2
           IF FUNCTION BTWO / 3 * 3 = 20 MOVE "Y" TO A2.
           DISPLAY "QUOTIENT FUNCTION  " WITH NO ADVANCING
           PERFORM ANSWER-P
           MOVE "N" TO A2
           IF BTWO / 3 * 3 = 20 MOVE "Y" TO A2.
           DISPLAY "QUOTIENT NO WORD   " WITH NO ADVANCING
           PERFORM ANSWER-P
           MOVE "N" TO A2
           IF O :: "GETB" / 3 * 3 = 20 MOVE "Y" TO A2.
           DISPLAY "QUOTIENT INLINE    " WITH NO ADVANCING
           PERFORM ANSWER-P
           MOVE "N" TO A2
           IF BPROP OF O / 3 * 3 = 20 MOVE "Y" TO A2.
           DISPLAY "QUOTIENT PROPERTY  " WITH NO ADVANCING
           PERFORM ANSWER-P.
       INTRINSIC-P.
           MOVE FUNCTION SQRT (FL) TO R1
           MOVE SQRT (FL) TO R2
           DISPLAY "MOVE INTRINSIC     " WITH NO ADVANCING
           PERFORM COMPARE-P
           COMPUTE R1 = FUNCTION SQRT (FL) * 3
           COMPUTE R2 = SQRT (FL) * 3
           DISPLAY "COMPUTE INTRINSIC  " WITH NO ADVANCING
           PERFORM COMPARE-P.
       CONTROL-P.
           IF FUNCTION DTWO (FL) / 3 * 3 = 20
               DISPLAY "DECIMAL FUNCTION   EQUAL"
           ELSE
               DISPLAY "DECIMAL FUNCTION   NOT EQUAL"
           END-IF
           IF DTWO (FL) / 3 * 3 = 20
               DISPLAY "DECIMAL NO WORD    EQUAL"
           ELSE
               DISPLAY "DECIMAL NO WORD    NOT EQUAL"
           END-IF
           IF E (BL / 20) / 3 * 3 = 20
               DISPLAY "NATIVE SUBSCRIPT   EQUAL"
           ELSE
               DISPLAY "NATIVE SUBSCRIPT   NOT EQUAL"
           END-IF
           STOP RUN.
       COMPARE-P.
           IF R1 = R2 DISPLAY "SAME" ELSE DISPLAY "DIFFERENT".
       ANSWER-P.
           IF A1 = A2 DISPLAY "SAME" ELSE DISPLAY "DIFFERENT".
