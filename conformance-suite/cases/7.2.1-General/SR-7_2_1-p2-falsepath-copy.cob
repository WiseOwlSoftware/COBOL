      *>--- conformance-case
      *> id: SR-7_2_1-p2-falsepath-copy
      *> rules: [SR-7.2.1-p2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: SR-7_2_1-p2-falsepath-control
      *> source-format: fixed
      *>---
      *> §2023:7.2.1: a COPY statement shall be syntactically correct
      *> in the initial source text. The line marked << has no text-
      *> name-1 or literal-1 (§2023:7.2.3.2), the one violation.
      *> Control: SR-7_2_1-p2-falsepath-control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPCPY.
       >>DEFINE X AS 1
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>IF X = 2
<<     COPY .
       >>END-IF
       PROCEDURE DIVISION.
           DISPLAY "CLOSED"
           STOP RUN.
