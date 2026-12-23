      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-values
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-ARGUMENT-FUNCTION  SQRT(-1) is 0.
      *> EC-BOUND-ODO  5 of 1 TO 3 gives 3 occurrences, 0 none.
      *> EC-BOUND-SUBSCRIPT  the store is lost, the read is empty.
      *> EC-DATA-INCOMPATIBLE  1A3 is read as 13.
      *> EC-RANGE-INDEX, EC-RANGE-PTR, EC-SIZE-ADDRESS  the index and
      *>     the pointer do not change.
      *> EC-RANGE-PERFORM-VARYING -1, 0, 1, 2 are the four values.
      *> EC-RANGE-INSPECT-SIZE  ALL replaces nothing, CHARACTERS BY uses
      *>     the first character, CONVERTING converts "a" and "b".
      *> EC-ORDER-NOT-SUPPORTED  "A" and "B" at level 999 give "=".
      *> EC-LOCALE-SIZE  the leftmost character of 1,234.50 is lost.
      *> EC-LOCALE-INVALID, EC-LOCALE-MISSING  the root locale formats
      *>     the date.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE QQ IS "zz-QQ"
           LOCALE US IS "en-US"
           LOCALE XX IS "xx-NOWHERE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M1 PIC S9 VALUE -1.
       01 R1 PIC S9V99 VALUE 7.
       01 N PIC 9 VALUE 3.
       01 TG.
          05 TE PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       01 X9 PIC X(9).
       01 T3 VALUE "ABC".
          05 E3 PIC X OCCURS 3 TIMES INDEXED BY IX.
       01 S3 PIC 9 VALUE 4.
       01 NT VALUE "123".
          05 N3 PIC 9 OCCURS 3 TIMES.
       01 X1 PIC X VALUE "Q".
       01 K1 PIC 9 VALUE 5.
       01 WX PIC X(3) VALUE "1A3".
       01 WN REDEFINES WX PIC 9(3).
       01 WR PIC 9(4).
       01 BIG PIC 9(18) VALUE 999999999999999999.
       01 V PIC S9 VALUE -1.
       01 C PIC 99 VALUE 0.
       01 P POINTER.
       01 Q POINTER.
       01 H PIC 9V9 VALUE 2.5.
       01 I6 PIC X(6) VALUE "abcabc".
       01 A2 PIC X(2) VALUE "ab".
       01 A3 PIC X(3) VALUE "xyz".
       01 S7 PIC ZZZZZZ9.99 LOCALE IS US SIZE IS 7.
       01 D20 PIC X(20).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R1 = FUNCTION SQRT(M1)
           IF R1 = 0 DISPLAY "ARGUMENT-FUNCTION ZERO".
           MOVE "ABC" TO TG
           MOVE 5 TO N
           MOVE TG TO X9
           DISPLAY "ODO 5 [" X9 "]"
           MOVE 0 TO N
           MOVE TG TO X9
           DISPLAY "ODO 0 [" X9 "]"
           MOVE "Z" TO E3 (S3)
           DISPLAY "SUBSCRIPT STORE " T3
           MOVE E3 (S3) TO X1
           DISPLAY "SUBSCRIPT READ [" X1 "]"
           MOVE N3 (S3) TO K1
           DISPLAY "SUBSCRIPT NUM " K1
           MOVE WN TO WR
           DISPLAY "INCOMPATIBLE " WR
           SET IX TO 1
           PERFORM 10 TIMES SET IX UP BY BIG END-PERFORM
           PERFORM 9 TIMES SET IX DOWN BY BIG END-PERFORM
           IF IX = 1 DISPLAY "RANGE-INDEX UNCHANGED".
           PERFORM VARYING IX FROM V BY 1 UNTIL IX > 2
               ADD 1 TO C
           END-PERFORM
           DISPLAY "PERFORM-VARYING " C
           SET P TO ADDRESS OF T3
           SET P UP BY 9223372036854775807
           SET Q TO P
           SET P UP BY 9223372036854775807
           IF P = Q DISPLAY "RANGE-PTR UNCHANGED".
           SET P TO ADDRESS OF T3
           SET Q TO P
           SET P UP BY H
           IF P = Q DISPLAY "SIZE-ADDRESS UNCHANGED".
           INSPECT I6 REPLACING ALL A2 BY A3
           DISPLAY "INSPECT ALL " I6
           INSPECT I6 REPLACING CHARACTERS BY A2
           DISPLAY "INSPECT CHARACTERS " I6
           MOVE "abcabc" TO I6
           MOVE "xy" TO A2
           INSPECT I6 CONVERTING "abc" TO A2
           DISPLAY "INSPECT CONVERTING " I6
           DISPLAY "ORDER "
             FUNCTION STANDARD-COMPARE("A" "B" 999)
           MOVE 1234.50 TO S7
           DISPLAY "LOCALE-SIZE [" S7 "]"
           MOVE FUNCTION LOCALE-DATE ("20140102" QQ) TO D20
           DISPLAY "LOCALE-INVALID [" D20 "]"
           MOVE FUNCTION LOCALE-DATE ("20140102" XX) TO D20
           DISPLAY "LOCALE-MISSING [" D20 "]"
           STOP RUN.
