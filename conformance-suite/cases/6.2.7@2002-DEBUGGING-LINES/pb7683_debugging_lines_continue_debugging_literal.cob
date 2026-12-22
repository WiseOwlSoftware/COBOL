      *>--- conformance-case
      *> id: pb7683_debugging_lines_continue_debugging_literal
      *> rules: [2002-GR-6.2.7-p3, 2002-SR-6.1.2.1-6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7683 - a literal on a debugging line, continued by the
      *> next debugging line. That line is "the next line that is not a
      *> comment line or a blank line" (§2002:6.2.4 p5) and begins with
      *> the quotation symbol §2002:6.1.2.1 SR6 asks for, so the line
      *> after it is no continuation line. With no WITH DEBUGGING MODE
      *> both debugging lines have the characteristics of a comment line
      *> (§2002:6.2.7 p3). Fails if the DISPLAY V line is read as the
      *> continuation, or if V is not the TWO of its VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7683E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(6) VALUE "TWO".
       PROCEDURE DIVISION.
           DISPLAY "ONE".
      D    MOVE "ABC"-
      D    "DEF" TO V.
           DISPLAY V.
           STOP RUN.
