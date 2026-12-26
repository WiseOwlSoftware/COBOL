      *>--- conformance-case
      *> id: pb5171-currency-sign-twice-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5171-currency-sign-twice-85-control
      *>---
      *> kb/Work PB5171. §1985:VI.4.5.2 prints "[CURRENCY SIGN IS literal-6]"
      *> with no ellipsis, and §1985:IV.2.1.5: the ellipsis "represents the
      *> position at which the user elects repetition". So the paragraph
      *> of 1985 takes one CURRENCY SIGN clause, and the second, the
      *> marked line, is not a form of the format. From 2002 the clause
      *> carries an ellipsis (pb5171-currency-sign-twice accepts it there).
      *> Fails if the clause is taken repeatedly at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5171C2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "L"
<<         CURRENCY SIGN IS "M".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM PIC L99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO A-ITEM.
           DISPLAY A-ITEM.
           STOP RUN.
