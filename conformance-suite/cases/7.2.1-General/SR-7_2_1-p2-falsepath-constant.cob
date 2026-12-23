      *>--- conformance-case
      *> id: SR-7_2_1-p2-falsepath-constant
      *> rules: [SR-7.2.1-p2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: SR-7_2_1-p2-falsepath-control
      *> source-format: fixed
      *>---
      *> §2023:7.2.1: a constant entry with a FROM phrase shall be
      *> syntactically correct in the initial source text. The line
      *> marked << names no compilation-variable (§2023:13.10.2), the
      *> one violation. Control: SR-7_2_1-p2-falsepath-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPCON.
       >>DEFINE X AS 1
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>IF X = 2
<<     01 C-NUM CONSTANT FROM.
       >>END-IF
       PROCEDURE DIVISION.
           DISPLAY "CLOSED"
           STOP RUN.
