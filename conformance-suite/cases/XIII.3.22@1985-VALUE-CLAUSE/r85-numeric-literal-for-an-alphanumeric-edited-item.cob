      *>--- conformance-case
      *> id: r85-numeric-literal-for-an-alphanumeric-edited-item
      *> rules: [1985-GR-XIII.3.22.4-1]
      *> flag: {kind: syntax, at: [85], why: "the clause and what it
      *>    conflicts with are written in the program"}
      *> control: r85-numeric-literal-for-an-alphabetic-item-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.22.4 GR1 b: "If the category of the item is
      *> alphabetic, alphanumeric, alphanumeric edited, or numeric
      *> edited, literal-1 in the VALUE clause must be a nonnumeric
      *> literal." The item is alphanumeric edited and the literal is
      *> numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7H15.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7ERPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
<<         02  COLUMN 1 PIC XBX VALUE 12.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
