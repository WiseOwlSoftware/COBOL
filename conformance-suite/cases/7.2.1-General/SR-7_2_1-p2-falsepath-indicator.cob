      *>--- conformance-case
      *> id: SR-7_2_1-p2-falsepath-indicator
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: SR-7_2_1-p2-falsepath-control
      *> source-format: fixed
      *>---
      *> §2023:7.2.1: fixed indicators shall be syntactically correct
      *> in the initial source text. The DISPLAY "BAD" line, in the
      *> false path, has X in the indicator area, the one violation.
      *> Control: SR-7_2_1-p2-falsepath-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S72P2I.
       PROCEDURE DIVISION.
       >>IF 1 = 2
<<    X    DISPLAY "BAD".
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
