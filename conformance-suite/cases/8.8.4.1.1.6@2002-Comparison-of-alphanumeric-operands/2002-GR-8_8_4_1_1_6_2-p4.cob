      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6_2-p4
      *> rules: [2002-GR-8.8.4.1.1.6.2-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.6.2 p4 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1        PIC X(3) VALUE "ABC".
       01  A2        PIC X(5) VALUE "ABC  ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A1 = A2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO EXCEPTION"
           ELSE
               DISPLAY FUNCTION EXCEPTION-STATUS
           END-IF
           STOP RUN.
