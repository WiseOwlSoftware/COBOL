      *>--- conformance-case
      *> id: replace-directly-after-a-parenthesis
      *> rules: [SR-7.2.4.3-2, 2014-SR-7.2.3.2-2, 2002-SR-7.1.3.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace_after_a_parenthesis_and_a_space
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR2 (§2014:7.2.3.2, §2002:7.1.3.2): "A REPLACE
      *> statement shall be preceded by a space except when it is the
      *> first statement in a compilation group." A left parenthesis is
      *> a separator that needs no space after it (§2023:8.3.5), so
      *> REPLACE is a word of its own on the marked line and the missing
      *> space is the one violation.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPPARN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE N = (REPLACE ==QQ== BY ==3==. QQ) * 10.
           IF N = 30 DISPLAY "THIRTY" ELSE DISPLAY "OTHER" END-IF.
           STOP RUN.
