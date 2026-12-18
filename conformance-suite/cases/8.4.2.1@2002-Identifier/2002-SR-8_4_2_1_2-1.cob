      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-1
      *> rules: [2002-SR-8.4.2.1.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR1 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-VALS PIC X(15) VALUE "ABCDEFGHIJKLMNO".
       01 T REDEFINES T-VALS.
          05 E PIC X(5) OCCURS 3 TIMES.
       01 N-VALS PIC X(3) VALUE "312".
       01 N REDEFINES N-VALS.
          05 K PIC 9 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY E(2)(2:3)
           DISPLAY E(K(1))(4:2)
           DISPLAY FUNCTION REVERSE(E(K(2))(1:3))
           DISPLAY E(K(K(2)))(K(1):K(3))
           STOP RUN.
