*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4635-concat-parenthesized-item
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
      *> PB4635 review R3-1 - ISO §2023:15.18.3 AR1: "Argument-1 and argument-2 shall be data items or literals of class alphabetic, alphanumeric,
      *> boolean, numeric or national." (U2) is an arithmetic expression enclosed in parentheses (§2023:8.8.1.1), not the data item it
      *> encloses, although class numeric is in the list: the wrapper hid the item from CONCAT's usage and sign rules (r3), and the
      *> argument compiled and printed the item's raw image where the bare spelling of a signed or scaled item is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATPARENITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U2    PIC 99 VALUE 12.
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT((U2) "A") TO T.
           STOP RUN.
*>--- test
*> id: pb4711-concat-boolean-expression
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
      *> PB4711 - ISO §2023:15.18.3 AR1: "Argument-1 and argument-2 shall be data items or literals of class alphabetic, alphanumeric,
      *> boolean, numeric or national." (cite.py --check OK). B1 B-AND B0 is a boolean expression (§2023:8.8.2), neither a data item nor a
      *> literal; §2023:15.3 type 3 ("a boolean expression or literal") belongs to the positions whose class is boolean, which CONCAT's
      *> argument is not (it names a SET of classes). The boolean data items B1 and B0 and the literal B"1" stay legal arguments
      *> (pb124_boolean_argument_boundary); the expression is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATBOOLEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1    PIC 1 VALUE B"1".
       01 B0    PIC 1 VALUE B"0".
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT("ab" B1 B-AND B0) TO T.
           STOP RUN.
*>--- test
*> id: pb4711-concat-parenthesized-boolean-item
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
      *> PB4711 - ISO §2023:15.18.3 AR1: "Argument-1 and argument-2 shall be data items or literals of class alphabetic, alphanumeric,
      *> boolean, numeric or national." (cite.py --check OK). (BB) is a boolean expression enclosed in parentheses (§2023:8.8.2), not the
      *> data item it encloses, so CONCAT((BB) "A") is refused as CONCAT((U2) "A") is (pb4635-concat-parenthesized-item); the bare
      *> CONCAT(BB "A") is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATPARENBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB    PIC 1(4) VALUE B"1010".
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT((BB) "A") TO T.
           STOP RUN.
*>--- test
*> id: pb4711-concat-parenthesized-boolean-literal
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
      *> PB4711 review R1-1 - ISO §2023:15.18.3 AR1: "Argument-1 and argument-2 shall be data items or literals of class alphabetic,
      *> alphanumeric, boolean, numeric or national." (cite.py --check OK). (B"1") is a boolean expression enclosed in parentheses
      *> (§2023:8.8.2), not the literal it encloses, so CONCAT((B"1") "A") is refused as CONCAT((BB) "A") is
      *> (pb4711-concat-parenthesized-boolean-item); the bare CONCAT(B"1" "A") is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATPARENBOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT((B"1") "A") TO T.
           STOP RUN.
*>--- test
*> id: pb4711-concat-term-then-parenthesized-boolean
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
      *> PB4711 review R1-3 - the argument scan ends an argument where a space-separated term follows a completed one, a grouping '('
      *> included, so CONCAT("A" (B"1")) is TWO arguments, not one boolean expression (§2023:8.8.2: every term of a boolean expression is
      *> joined by a B-operator). The second is a boolean expression enclosed in parentheses, which §2023:15.18.3 AR1 ("data items or
      *> literals ...", cite.py --check OK) refuses in the argument-2 position as it does in argument-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATTERMPAREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT("A" (B"1")) TO T.
           STOP RUN.
*>--- test
*> id: pb4766-counter-register-concat-below-2023
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
      *> PB4766 (the below-2023 refusal of pb4766_counter_register_concat_baseconvert_argument: CONCAT and BASECONVERT were introduced by 2023, COBOL1502).
      *> ISO §2023:15.18.3 AR1: "Argument-1 and argument-2 shall be data items or literals of class alphabetic, alphanumeric,
      *> boolean, numeric or national." and §2023:15.12.3 AR1: argument-1 "shall be a usage display or national data item or literal, and,
      *> if the base specified in argument-2 is less than 11, shall also be an unsigned integer data item or literal" (both
      *> cite.py --check OK). LINAGE-COUNTER "references a temporary unsigned integer data item of class and category numeric whose
      *> size is equal to the page size specified in the LINAGE clause" (§2023:8.4.3.14.4 GR1), so written bare it is a legal argument of
      *> both functions. Its size is the page size, LINAGE IS 20 LINES, so two digits, and the register is 1 after OPEN OUTPUT
      *> (pb1153_counter_register_character_image): the item's image is "01". CONCAT of "01" and "A" is "01A" (§2023:15.18.4 RV1,
      *> the characters of the arguments in order) and BASECONVERT of 01 from base 10 to base 2 is "1". The legs fail if the
      *> register has no image at a string-function argument, which compiled clean and aborted at run time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4766CTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4766-counter-arg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       WORKING-STORAGE SECTION.
       01 R1    PIC X(10).
       01 R2    PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE FUNCTION CONCAT(LINAGE-COUNTER "A") TO R1
           DISPLAY "CONCAT [" R1 "]"
           MOVE FUNCTION BASECONVERT(LINAGE-COUNTER 10 2) TO R2
           DISPLAY "BASECONV [" R2 "]"
           CLOSE F
           STOP RUN.
*>--- test
*> id: pb4635_unparenthesized_data_item_arguments
*> rules: [AR-15.18.3-1, AR-15.12.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4635 review R3-1. ISO §2023:15.18.3 AR1: "Argument-1 and argument-2 shall be data items or literals of class alphabetic,
      *> alphanumeric, boolean, numeric or national." (cite.py --check OK) and §2023:15.12.3 AR1: "Argument-1 is the input data item to be
      *> converted and shall be a usage display or national data item or literal" (cite.py --check OK). The refusals of the parenthesized
      *> spellings are the pb4635-concat-parenthesized-item and pb4635-baseconvert-parenthesized-argument-1 cases; this case holds the
      *> other side, so the shape rule cannot grow into a refusal of a legal argument: an unsigned integer item, a reference-modified
      *> item, a group item, a nested function-identifier (§2023:8.4.3.2.4 GR1: a temporary data item) and literals of every written class.
      *>
      *> EXPECTED VALUES: U2 = 12 concatenates as its two digits (§2023:15.18.4 RV1), AB(2:2) of "WXYZ" is "XY", UPPER-CASE("ab") is "AB", the
      *> group GH is "GH", so "12-XYABGH"; 12 in base 16 is "C" and the literal 255 in base 16 is "FF" (§2023:15.12.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4635DATAITEMARGS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U2 PIC 99 VALUE 12.
       01 AB PIC X(4) VALUE "WXYZ".
       01 GH.
          05 FILLER PIC X VALUE "G".
          05 FILLER PIC X VALUE "H".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "CONCAT=" FUNCTION CONCAT(U2 "-" AB(2:2) FUNCTION UPPER-CASE("ab") GH)
           DISPLAY "BASE16=" FUNCTION BASECONVERT(U2 10 16)
           DISPLAY "LITERAL=" FUNCTION BASECONVERT(255 10 16)
           GOBACK.
       END PROGRAM PB4635DATAITEMARGS.
*>--- test
*> id: pb4766_counter_register_concat_baseconvert_argument
*> rules: [AR-15.18.3-1, AR-15.12.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB4766 - ISO §2023:15.18.3 AR1: "Argument-1 and argument-2 shall be data items or literals of class alphabetic, alphanumeric,
      *> boolean, numeric or national." and §2023:15.12.3 AR1: argument-1 "shall be a usage display or national data item or literal, and,
      *> if the base specified in argument-2 is less than 11, shall also be an unsigned integer data item or literal" (both
      *> cite.py --check OK). LINAGE-COUNTER "references a temporary unsigned integer data item of class and category numeric whose
      *> size is equal to the page size specified in the LINAGE clause" (§2023:8.4.3.14.4 GR1), so written bare it is a legal argument of
      *> both functions. Its size is the page size, LINAGE IS 20 LINES, so two digits, and the register is 1 after OPEN OUTPUT
      *> (pb1153_counter_register_character_image): the item's image is "01". CONCAT of "01" and "A" is "01A" (§2023:15.18.4 RV1,
      *> the characters of the arguments in order) and BASECONVERT of 01 from base 10 to base 2 is "1". The legs fail if the
      *> register has no image at a string-function argument, which compiled clean and aborted at run time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4766CTRARG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4766-counter-arg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       WORKING-STORAGE SECTION.
       01 R1    PIC X(10).
       01 R2    PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE FUNCTION CONCAT(LINAGE-COUNTER "A") TO R1
           DISPLAY "CONCAT [" R1 "]"
           MOVE FUNCTION BASECONVERT(LINAGE-COUNTER 10 2) TO R2
           DISPLAY "BASECONV [" R2 "]"
           CLOSE F
           GOBACK.
END PROGRAM PB4766CTRARG.
*>--- test
*> id: pb4635-concat-parenthesized-bit-item
*> rules: [AR-15.18.3-2]
*> portable: unverified
*>---
      *> PB4635 review R1-1 - ISO §2023:15.18.3 AR2: "If any argument is usage national, all arguments shall be usage national, otherwise all
      *> arguments shall be usage display." (cite.py --check OK). BT is an item of usage bit, which is neither, and the grouping
      *> parentheses of (BT) (a boolean expression enclosed in parentheses, §2023:8.8.2) do not change the representation of the value it
      *> names: CONCAT(BT "A") is refused and so is CONCAT((BT) "A"). The parenthesized item bound to a boolean operand, which the
      *> usage reader answered null for, and the screen failed open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATPARENBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT    PIC 1(4) USAGE BIT VALUE B"1010".
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT((BT) "A") TO T.
           STOP RUN.
*>--- test
*> id: pb4635-concat-parenthesized-display-national-mix
*> rules: [AR-15.18.3-2]
*> portable: unverified
*>---
      *> PB4635 review R1-1 - ISO §2023:15.18.3 AR2: "If any argument is usage national, all arguments shall be usage national, otherwise all
      *> arguments shall be usage display." (cite.py --check OK). (BB) is a usage display boolean item, N"A" a national literal, so the
      *> mix is refused exactly as CONCAT(BB N"A") is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCONCATPARENMIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB    PIC 1(4) VALUE B"1010".
       01 T     PIC N(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT((BB) N"A") TO T.
           STOP RUN.
