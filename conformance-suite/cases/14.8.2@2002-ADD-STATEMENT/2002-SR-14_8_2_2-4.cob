      *>--- conformance-case
      *> id: 2002-SR-14_8_2_2-4
      *> rules: [2002-SR-14.8.2.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR4 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDGIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-NUM      PIC 9(3)     VALUE 12.
       01  B-NUM      PIC 9(3)V99  VALUE 3.50.
       01  E-EDIT     PIC ZZ9.99.
       01  N-INT      PIC 9(4).
       01  N-INT-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD A-NUM TO B-NUM GIVING E-EDIT N-INT
           DISPLAY E-EDIT
           MOVE N-INT TO N-INT-E
           DISPLAY N-INT-E
           STOP RUN.
