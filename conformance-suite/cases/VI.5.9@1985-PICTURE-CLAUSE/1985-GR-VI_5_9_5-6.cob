      *>--- conformance-case
      *> id: 1985-GR-VI_5_9_5-6
      *> rules: [1985-GR-VI.5.9.5-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR6. The table of the editing sign control
      *> symbols: for a data item positive or zero + gives +, - a space,
      *> CR and DB two spaces; for a negative one they give -, -, CR and
      *> DB. Each of the four is shown with a negative value and with
      *> zero. The currency symbol "can be preceded by either a '+' or a
      *> '-' symbol": E5 has - before it. Fails if zero is taken for
      *> negative, a sign stands at the wrong place, or - before the
      *> currency symbol is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIXINS.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC +999.
       01  E2 PIC -999.
       01  E3 PIC $999CR.
       01  E4 PIC $999DB.
       01  E5 PIC -$99.
       PROCEDURE DIVISION.
       P1.
           MOVE 12 TO E1.
           DISPLAY E1.
           MOVE -12 TO E1.
           DISPLAY E1.
           MOVE 5 TO E2.
           DISPLAY "[" E2 "]".
           MOVE -5 TO E2.
           DISPLAY "[" E2 "]".
           MOVE -7 TO E3.
           DISPLAY E3.
           MOVE 7 TO E3.
           DISPLAY "[" E3 "]".
           MOVE -7 TO E4.
           DISPLAY E4.
           MOVE 0 TO E1 E2 E3 E4.
           DISPLAY "[" E1 "][" E2 "][" E3 "][" E4 "]".
           MOVE -5 TO E5.
           DISPLAY "[" E5 "]".
           STOP RUN.
