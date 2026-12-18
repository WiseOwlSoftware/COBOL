      *>--- conformance-case
      *> id: 2002-GR-8_2-p3
      *> rules: [2002-GR-8.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p3 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Since the runtime locale is set by the environment,
      *> what program output could show that locale values were bound at
      *> runtime rather than at compile time? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 123.
       01 M PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           SET LOCALE LC-ALL TO USER-DEFAULT
           ADD 100 TO N GIVING M
           DISPLAY N
           DISPLAY M
           DISPLAY "DONE"
           STOP RUN.
