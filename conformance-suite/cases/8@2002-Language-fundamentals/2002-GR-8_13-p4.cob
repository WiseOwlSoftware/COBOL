      *>--- conformance-case
      *> id: 2002-GR-8_13-p4
      *> rules: [2002-GR-8.13-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.13 p4 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Can any program's source or run-time output show
      *> whether a compiler provides the user mechanism to choose
      *> whether compiling a unit updates the external repository, given
      *> the 2002 text names neither form nor effect? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPOTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TEXT PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           DISPLAY UPPER-CASE(WS-TEXT)
           DISPLAY REVERSE("xyz")
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM REPOTEST.
