      *>--- conformance-case
      *> id: r85-picture-edited-with-each-symbol
      *> rules: [1985-GR-VI.5.9.4-5, 1985-GR-VI.5.9.4-6,
      *>    1985-GR-VI.5.9.5-1, 1985-GR-VI.5.9.5-2, 1985-GR-VI.5.9.5-6,
      *>    1985-SR-VI.5.9.6-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR5a: the string of an alphanumeric edited item
      *> is a combination of A, X, 9, B, 0 and /. A9B/XX0 of "K7*Z" is
      *> "K7 /*Z0".
      *> §1985:VI.5.9.4 GR6a: the string of a numeric edited item is a
      *> combination of B / P V Z 0 9 , . * + - CR DB and the currency
      *> symbol. Each stands in one item below. 9/9PP of 3400 holds the
      *> digits 3 and 4 and the slant; Z9V9- of -1.5 holds " 15-", for
      *> V is no position.
      *> §1985:VI.5.9.5 GR6, the table of results: CR and DB are two
      *> spaces for a positive value and the letters for a negative
      *> one, + is + or -, - is a space or -.
      *> §1985:VI.5.9.5 GR1 and GR2: the numeric edited items take each
      *> type of editing: simple insertion (E1), special insertion
      *> (E4), fixed insertion (E6 to E9), floating insertion (EA:
      *> $$9.99 of 5.6 is " $5.60"), suppression with spaces (E4) and
      *> with asterisks (E5).
      *> EB, EC and ED have B, 0 and / as their only editing symbol and
      *> are numeric edited too (GR6a.2): the value 5 is 005 in their
      *> three positions of 9. An alphanumeric edited item has the 5
      *> on the left.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EDSY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC A9B/XX0.
       01  E1 PIC 9B9/90.
       01  E2 PIC 9/9PP.
       01  E3 PIC Z9V9-.
       01  E4 PIC Z,Z99.9.
       01  E5 PIC **9.
       01  E6 PIC +99.
       01  E7 PIC -99.
       01  E8 PIC $99CR.
       01  E9 PIC $99DB.
       01  EA PIC $$9.99.
       01  EB PIC 9B99.
       01  EC PIC 9990.
       01  ED PIC 9/99.
       PROCEDURE DIVISION.
       P1.
           MOVE "K7*Z" TO A1.
           MOVE 123 TO E1.
           MOVE 3400 TO E2.
           MOVE -1.5 TO E3.
           MOVE 1234.5 TO E4.
           MOVE 4 TO E5.
           MOVE 7 TO E6 E7 E8 E9.
           MOVE 5.6 TO EA.
           DISPLAY "[" A1 "][" E1 "][" E2 "][" E3 "][" E4 "]".
           DISPLAY "[" E5 "][" E6 "][" E7 "][" E8 "][" E9 "]".
           MOVE -8 TO E6 E7 E8 E9.
           DISPLAY "[" E6 "][" E7 "][" E8 "][" E9 "][" EA "]".
           MOVE 5 TO EB EC ED.
           DISPLAY "[" EB "][" EC "][" ED "]".
           STOP RUN.
