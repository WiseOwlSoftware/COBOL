      *>--- conformance-case
      *> id: r85-class-two-characters-in-later-operand
      *> rules: [1985-SR-VI.4.5.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-class-two-characters-in-later-operand-control
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.3 SR11, of the literals of the literal-4 phrase:
      *> "If nonnumeric and associated with a THROUGH phrase, must each
      *> be one character in length." The clause has two operands, and
      *> the literal of two characters stands in the second. Fails if
      *> only the first operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CLS-1 IS "X" "A" THROUGH "CD".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "XBA".
       01  V PIC X(3) VALUE "XBE".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W IS CLS-1 DISPLAY "W IN" ELSE DISPLAY "W OUT".
           IF V IS CLS-1 DISPLAY "V IN" ELSE DISPLAY "V OUT".
           STOP RUN.
