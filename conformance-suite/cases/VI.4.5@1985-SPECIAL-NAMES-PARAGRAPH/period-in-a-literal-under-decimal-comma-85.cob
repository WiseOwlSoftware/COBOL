      *>--- conformance-case
      *> id: period-in-a-literal-under-decimal-comma-85
      *> rules: [1985-GR-VI.4.5.4-12]
      *> flag: {kind: syntax, at: [85],
      *>    why: "The rule says which character a numeric literal is
      *>    written with, and the literal is in the source text"}
      *> control: period-in-a-literal-under-decimal-comma-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR12: "The clause DECIMAL-POINT IS COMMA means
      *> that the functions of comma and period are exchanged in the
      *> character-string of the PICTURE clause and in numeric
      *> literals." The decimal point of a literal is then the comma,
      *> and the period of the marked line is none; the control writes
      *> 12,5. Fails if both characters are taken for the decimal
      *> point.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPCPER85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(5)V99.
       01  E PIC Z(4)9,99.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE 12.5 TO N.
           MOVE N TO E.
           DISPLAY E.
           STOP RUN.
