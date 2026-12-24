      *>--- conformance-case
      *> id: switch_condition_without_its_declaration
      *> rules: [2002-SR-8.8.4.1.5-p1, 2002-FMT-8.8.4.1.5.1]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.5: the switch-name and the on or off value
      *> of a switch-status condition "shall be named in the
      *> SPECIAL-NAMES paragraph of the environment division". This
      *> program has no such paragraph and no other declaration of
      *> C-ON, so the condition is illegal. The accepted form
      *> writes a switch-name, which is the implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWUNDEF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF C-ON
               DISPLAY "ON"
           END-IF
           STOP RUN.
