      *>--- conformance-case
      *> id: 2002-GR-8_2-p4
      *> rules: [2002-GR-8.2-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p4 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Must a 2002 implementation provide a system-default
      *> and a user-default locale, and with what observable effect on a
      *> program? The text says only that operating environments 'might'
      *> provide them. Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N        PIC 9(3) VALUE 123.
       01 E        PIC ZZ9.99.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO USER-DEFAULT
           MOVE N TO E
           DISPLAY "USER-DEFAULT " E
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           ADD 1 TO N
           MOVE N TO E
           DISPLAY "SYSTEM-DEFAULT " E
           STOP RUN.
