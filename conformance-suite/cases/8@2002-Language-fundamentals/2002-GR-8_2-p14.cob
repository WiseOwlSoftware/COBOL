      *>--- conformance-case
      *> id: 2002-GR-8_2-p14
      *> rules: [2002-GR-8.2-p14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p14 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What observable behavior, if any, must a conforming
      *> program show when the LC_ALL locale contains categories or
      *> cultural elements that COBOL does not use? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * LC_ALL may hold more than COBOL uses; extras are ignored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 2.
       01 B PIC 99 VALUE 3.
       01 C PIC 99.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           DISPLAY "LC_ALL SET"
           ADD A B GIVING C
           DISPLAY "SUM " C
           STOP RUN.
