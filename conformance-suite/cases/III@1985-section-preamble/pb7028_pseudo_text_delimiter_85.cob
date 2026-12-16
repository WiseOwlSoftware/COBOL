      *>--- conformance-case
      *> id: pb7028_pseudo_text_delimiter_85
      *> rules: [1985-SR-III.2-p230]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:III.2 p230 (cite.py: OK): "Pseudo-Text
      *> Delimiter. Two contiguous equal sign (=) characters used to
      *> delimit pseudo-text."
      *> The REPLACE statement's operands are pseudo-text, and "Each
      *> matched occurrence of pseudo-text-1 in the source program is
      *> replaced by the corresponding pseudo-text-2" (§1985:XII.3.4 GR1,
      *> cite.py: OK). Each pseudo-text is written between two pseudo-text
      *> delimiters, ==, and the delimiters are no part of the text.
      *> Derivation: the first REPLACE turns the data-name ALPHA of the
      *> source below into BETA (a one-word pseudo-text), so the data
      *> item is BETA and the DISPLAY of BETA shows its value ABC. The
      *> second REPLACE turns the two-word pseudo-text MOVE "X" into
      *> MOVE "Y": the statement moves Y to R, and R shows Y. The
      *> equal sign inside a nonnumeric literal is no delimiter: the
      *> third DISPLAY shows "=".
      *> How it can fail: a compiler that keeps the delimiters in the
      *> replacement text (the statement then does not translate) or
      *> replaces nothing (ALPHA is then undefined).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028PTX.
       REPLACE ==ALPHA== BY ==BETA==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ALPHA  PIC X(3) VALUE "ABC".
       01  R      PIC X.
       REPLACE ==MOVE "X" TO R== BY ==MOVE "Y" TO R==.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " BETA.
           MOVE "X" TO R.
           DISPLAY "B " R.
           DISPLAY "C " "=".
           STOP RUN.
