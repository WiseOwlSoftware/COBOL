      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p7
      *> rules: [2002-SR-8.3.1.1.1-p7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p7 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> If an EXTERNAL data item or a program-name contains extended
      *> letters, must a conforming compiler accept it, or may it
      *> refuse? The 2002 text leaves this to the implementor, so no
      *> fixed outcome can be witnessed. Placed from the audit's draft,
      *> its confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO SHARED-ITEM
           DISPLAY SHARED-ITEM
           CALL "EXTSUB"
           DISPLAY SHARED-ITEM
           STOP RUN.
       END PROGRAM EXTMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(5) EXTERNAL.
       PROCEDURE DIVISION.
           MOVE "WORLD" TO SHARED-ITEM
           GOBACK.
       END PROGRAM EXTSUB.
