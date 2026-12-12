*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4635-length-parenthesized-boolean-item
*> rules: [AR-15.50.3-1]
*> portable: unverified
*>---
      *> PB4635 review R3-3 - ISO §2023:15.50.3 AR1: "Argument-1 shall be an alphanumeric, national, or boolean literal; a data item of any
      *> class or category; a based entry; or a type-name." (BB) is "a boolean expression enclosed in parentheses" (§2023:8.8.2), none of
      *> those, exactly as (I2) is an arithmetic expression (§2023:8.8.1.1) and LENGTH((I2)) is refused: the argument binder returned the
      *> boolean one as the item BB, so LENGTH((BB)) printed 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGLENGTHPARENBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB    PIC 1(4) VALUE B"1010".
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH((BB)).
           STOP RUN.
*>--- test
*> id: pb4712-length-parenthesized-boolean-function
*> rules: [AR-15.50.3-1]
*> portable: unverified
*>---
      *> PB4712 - ISO §2023:15.50.3 AR1: "Argument-1 shall be an alphanumeric, national, or boolean literal; a data item of any class or
      *> category; a based entry; or a type-name." FUNCTION BOOLEAN-OF-INTEGER(5 4) written bare is a function-identifier (a
      *> temporary data item, §2023:8.4.3.2.4 GR1) and LENGTH of it is 4 boolean positions. Enclosed in parentheses it is "a boolean
      *> expression enclosed in parentheses" (§2023:8.8.2), none of the alternatives, as LENGTH((BB)) is refused
      *> (pb4635-length-parenthesized-boolean-item): the call stayed a function-identifier and LENGTH((FUNCTION
      *> BOOLEAN-OF-INTEGER(5 4))) printed 0004.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGLENGTHPARENBOOLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH((FUNCTION BOOLEAN-OF-INTEGER(5 4))).
           STOP RUN.
*>--- test
*> id: pb4712-length-parenthesized-counter-register
*> rules: [AR-15.50.3-1]
*> portable: unverified
*>---
      *> PB4712 review R1-1 - the counter-register twin of the parenthesized function-identifier refusals. LINAGE-COUNTER written
      *> bare "references a temporary unsigned integer data item" (8.4.3.14.4 r1), so FUNCTION LENGTH (15.50.3 r1, "a data item of any class or category") admits it (pb1153_counter_register_*).
      *> Enclosed in parentheses it is "an arithmetic expression enclosed in parentheses" (8.8.1.1), the same as (I2), which is
      *> refused: the expression binder drops the parentheses, and the argument screens read the bound tree, which is the register's.
      *> Expected: COBOL1627.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGLENGTHPARENCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4712-counter.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       WORKING-STORAGE SECTION.
       01 I2    PIC S9(4) VALUE -7.
       01 X9    PIC X(9) VALUE "ABC".
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH((LINAGE-COUNTER)).
           STOP RUN.
*>--- test
*> id: pb4712-length-parenthesized-numeric-function
*> rules: [AR-15.50.3-1]
*> portable: unverified
*>---
      *> PB4712 - ISO §2023:15.50.3 AR1: "Argument-1 shall be an alphanumeric, national, or boolean literal; a data item of any class or
      *> category; a based entry; or a type-name." FUNCTION ABS(I2) written bare is a function-identifier, which "references a
      *> temporary data item" (§2023:8.4.3.2.4 GR1), so LENGTH(FUNCTION ABS(I2)) is legal (pb1398_length_of_function_result). Enclosed in
      *> parentheses it is "an arithmetic expression enclosed in parentheses" (§2023:8.8.1.1), the same as LENGTH((I2)), which is refused:
      *> the argument binder kept the call a function-identifier and LENGTH((FUNCTION ABS(I2))) printed 0004.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGLENGTHPARENNUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I2    PIC S9(4) VALUE -7.
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH((FUNCTION ABS(I2))).
           STOP RUN.
*>--- test
*> id: pb4764-length-parenthesized-variable-length-group-length
*> rules: [AR-15.50.3-1]
*> portable: unverified
*>---
      *> PB4764 - ISO §2023:15.50.3 AR1: argument-1 is a data item of any class or category, a literal of the listed classes, a based entry or
      *> a type-name. FUNCTION LENGTH (VG) written bare is a function-identifier (§2023:8.4.3.2.4 GR1) and admitted
      *> (pb4764_length_of_variable_length_group_length); enclosed in parentheses it is "an arithmetic expression enclosed in
      *> parentheses" (§2023:8.8.1.1), as LENGTH((FUNCTION ABS(I2))) is (pb4712-length-parenthesized-numeric-function), and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGLENGTHPARENVGLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K     PIC 9 VALUE 3.
       01 VG.
          05 T  PIC X OCCURS 1 TO 9 DEPENDING ON K.
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH((FUNCTION LENGTH(VG))).
           STOP RUN.
*>--- test
*> id: pb4764_length_of_variable_length_group_extreme
*> rules: [AR-15.50.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB4764 review R1-1 - a class test over FUNCTION LENGTH (VG), a variable-length group's run-time LENGTH. ISO §2023:8.8.4.4.3 SR6
      *> needs a numeric identifier-1 and §2023:8.4.3.2.4 GR1 makes the function-identifier a temporary data item, so FARTHEST-FROM-ZERO and
      *> NEAREST-TO-ZERO (§2023:8.8.4.4.4 GR3 g and its sibling) are legal; LENGTH is an integer function, so its value 3 is neither the
      *> farthest value nor the nearest nonzero one (1) of the returned-value item. Each test was a run-time abort for want of a range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4764EXTREME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K     PIC 9 VALUE 3.
       01 VG.
          05 T  PIC X OCCURS 1 TO 9 DEPENDING ON K.
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH(VG) IS FARTHEST-FROM-ZERO
              DISPLAY "L-FAR"
           ELSE
              DISPLAY "L-NOT-FAR"
           END-IF
           IF FUNCTION BYTE-LENGTH(VG) IS NEAREST-TO-ZERO
              DISPLAY "B-NEAR"
           ELSE
              DISPLAY "B-NOT-NEAR"
           END-IF
           MOVE 1 TO K
           IF FUNCTION LENGTH(VG) IS NEAREST-TO-ZERO
              DISPLAY "L1-NEAR"
           ELSE
              DISPLAY "L1-NOT-NEAR"
           END-IF
           GOBACK.
END PROGRAM PB4764EXTREME.
*>--- test
*> id: pb4712_function_identifier_length_arguments
*> rules: [AR-15.50.3-1, AR-15.14.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB4712 - the legal side of the parenthesized-function refusals (pb4712-length-parenthesized-numeric-function,
      *> pb4712-length-parenthesized-boolean-function, pb4712-byte-length-parenthesized-numeric-function). ISO §2023:15.50.3 AR1 and
      *> §2023:15.14.3 AR1 admit "a data item of any class or category", and a function-identifier "references a temporary data item"
      *> (§2023:8.4.3.2.4 GR1), so each bare function below is a legal argument:
      *>   ABS(I2)                    - a copy of its argument's item, S9(4): 4 positions, 4 bytes (§2023:15.4.1, DOC-A.1-92);
      *>   BOOLEAN-OF-INTEGER(5 4)    - 4 boolean positions (§2023:15.50.4 RV1), occupying one byte (§2023:15.14.4 RV4);
      *>   UPPER-CASE(X9)             - an alphanumeric result of the argument's 9 positions (§2023:15.2 GR1).
      *> A parenthesis INSIDE the function's own argument list is not the argument's: ABS((I2)) is still a bare function.
      *> Each leg can fail by the argument's parentheses being read as the argument's own, or by the function-identifier arm losing the
      *> bare spelling that the parenthesized refusal now separates from it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4712ACCEPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I2    PIC S9(4) VALUE -7.
       01 X9    PIC X(9) VALUE "ABC".
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH(FUNCTION ABS(I2))
           DISPLAY "L-ABS " N
           COMPUTE N = FUNCTION BYTE-LENGTH(FUNCTION ABS(I2))
           DISPLAY "B-ABS " N
           COMPUTE N = FUNCTION LENGTH(FUNCTION ABS((I2)))
           DISPLAY "L-ABS-P " N
           COMPUTE N = FUNCTION LENGTH(FUNCTION BOOLEAN-OF-INTEGER(5 4))
           DISPLAY "L-BOOL " N
           COMPUTE N = FUNCTION BYTE-LENGTH(FUNCTION BOOLEAN-OF-INTEGER(5 4))
           DISPLAY "B-BOOL " N
           COMPUTE N = FUNCTION LENGTH(FUNCTION UPPER-CASE(X9))
           DISPLAY "L-UPPER " N
           GOBACK.
END PROGRAM PB4712ACCEPT.
*>--- test
*> id: pb4764_length_of_variable_length_group_length
*> rules: [AR-15.50.3-1, AR-15.14.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB4764 - the length of a function-identifier whose value is a variable-length group's LENGTH. ISO §2023:15.50.3 AR1 and §2023:15.14.3 AR1
      *> admit "a data item of any class or category", and a function-identifier "references a temporary data item" (§2023:8.4.3.2.4 GR1),
      *> so FUNCTION LENGTH (FUNCTION LENGTH (VG)) is legal, and the same bare function inside BYTE-LENGTH. The temporary's
      *> characteristics are the implementor's (§2023:15.4.1, DOC-A.1-92), GnuCOBOL 3.2.0's by CLAUDE.md rule 1: the run-time LENGTH of a
      *> variable-length group is a 4-byte binary item, so each leg is 4 whatever the group's current length (3 here). The inner
      *> LENGTH (VG) is the current length (§2023:15.50.4 RV4b), 3.
      *> Each leg was refused COBOL1627 as "an arithmetic expression" because the argument's BoundBinary sum had no arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4764ACCEPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K     PIC 9 VALUE 3.
       01 VG.
          05 T  PIC X OCCURS 1 TO 9 DEPENDING ON K.
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH(VG)
           DISPLAY "L-VG " N
           COMPUTE N = FUNCTION LENGTH(FUNCTION LENGTH(VG))
           DISPLAY "L-L-VG " N
           COMPUTE N = FUNCTION LENGTH(FUNCTION BYTE-LENGTH(VG))
           DISPLAY "L-B-VG " N
           COMPUTE N = FUNCTION BYTE-LENGTH(FUNCTION LENGTH(VG))
           DISPLAY "B-L-VG " N
           COMPUTE N = FUNCTION BYTE-LENGTH(FUNCTION BYTE-LENGTH(VG))
           DISPLAY "B-B-VG " N
           GOBACK.
END PROGRAM PB4764ACCEPT.
