      *>--- conformance-case
      *> id: 2002-SR-7_2_13_2-4
      *> rules: [2002-SR-7.2.13.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.13.2 SR4 (IF directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       >>DEFINE FLAGV AS 1
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF FLAGV = 1
           DISPLAY "FIRST TEXT-1"
       >>ELSE
           DISPLAY "FIRST TEXT-2"
       >>END-IF
       >>IF FLAGV = 2
           DISPLAY "SECOND TEXT-1"
       >>ELSE
           DISPLAY "SECOND TEXT-2"
       >>END-IF
           STOP RUN.
