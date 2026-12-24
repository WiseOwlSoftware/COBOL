      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_27-2
      *> rules: [2002-SR-8.10-T1.27, 2014-SR-8.10-T1.36]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 27 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.10 Table 1 row 27: LC_CTYPE is reserved only in the SET
      *> statement; elsewhere (SR3 of 8.3.1.1) it is a user-defined word.
      *> Both halves in one program: a data-name LC_CTYPE and SET LOCALE LC_CTYPE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LC_CTYPE PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_CTYPE TO USER-DEFAULT
           DISPLAY "SET OK"
           SET LOCALE LC_CTYPE TO SYSTEM-DEFAULT
           DISPLAY LC_CTYPE
           MOVE "WORLD" TO LC_CTYPE
           DISPLAY LC_CTYPE
           STOP RUN.
