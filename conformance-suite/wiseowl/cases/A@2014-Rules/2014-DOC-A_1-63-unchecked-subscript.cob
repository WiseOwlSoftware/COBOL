      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT, the table of a record that no REDEFINES
      *>   clause and no CALL reaches. An occurrence out of range is an
      *>   empty value: DISPLAY shows no character, MOVE gives spaces
      *>   and a numeric element is 0. A store, an ADD and a STRING into
      *>   it are lost, and STRING meets its overflow condition.
      *> A subscript that is not an integer loses its fraction: 2.5 is
      *>   occurrence 2, and 0.5 is occurrence 0, out of range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T3 VALUE "ABC".
          05 E3 PIC X OCCURS 3 TIMES.
       01 GT VALUE "1122".
          05 GE OCCURS 2 TIMES.
             10 GA PIC X.
             10 GB PIC 9.
       01 H PIC 9V9 VALUE 2.5.
       01 L PIC 9V9 VALUE 0.5.
       01 Z PIC S9 VALUE 0.
       01 M PIC S9 VALUE -1.
       01 F PIC 9 VALUE 4.
       01 X4 PIC X(4) VALUE "QQQQ".
       01 K PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "READ [" E3 (Z) "] [" E3 (M) "] [" E3 (F) "]".
           MOVE E3 (F) TO X4.
           DISPLAY "MOVE [" X4 "]".
           MOVE GB (F) TO K.
           DISPLAY "NUMBER " K.
           MOVE "QQQQ" TO X4.
           MOVE GE (F) TO X4.
           DISPLAY "GROUP [" X4 "]".
           MOVE "Q" TO E3 (Z).
           MOVE "Q" TO E3 (F).
           STRING "ab" DELIMITED BY SIZE INTO E3 (F)
               ON OVERFLOW DISPLAY "STRING OVERFLOW"
           END-STRING.
           MOVE "77" TO GE (F).
           ADD 1 TO GB (Z).
           DISPLAY "STORES LOST " T3 " " GT.
           DISPLAY "FRACTION [" E3 (H + 0) "] [" E3 (L + 0) "]".
           MOVE "Z" TO E3 (H + 0).
           DISPLAY "FRACTION STORE " T3.
           STOP RUN.
