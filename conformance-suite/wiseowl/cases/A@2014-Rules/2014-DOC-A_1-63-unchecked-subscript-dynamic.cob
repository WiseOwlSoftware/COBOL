      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-dynamic
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-BOUND-SUBSCRIPT, a dynamic-capacity table. A read past the
      *>   capacity gives the value of a new occurrence (INITIALIZED
      *>   VALUE 4) and leaves the capacity.
      *> EC-BOUND-TABLE-LIMIT. A store or an ADD past the largest
      *>   capacity is lost and leaves the capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 E PIC 9 OCCURS DYNAMIC CAPACITY IN CAP FROM 2
             INITIALIZED VALUE 4.
       01 BIG PIC 9(12) VALUE 300000000000.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "READ [" E (5) "]".
           MOVE CAP TO K.
           DISPLAY "CAPACITY " K.
           MOVE 7 TO E (BIG).
           ADD 1 TO E (BIG).
           MOVE CAP TO K.
           DISPLAY "CAPACITY " K.
           DISPLAY G.
           STOP RUN.
