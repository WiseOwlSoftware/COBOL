      *>--- conformance-case
      *> id: pb7005_all_literal_opposite_literal_2002
      *> rules: [GR-8.3.3.6.4-2]
      *> accept: [2002, 2014, 2023]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7005 - ALL literal opposite a literal from 2002.
      *> §2002:8.3.1.2.5.3 GR2b (cite.py: OK) repeats a figurative
      *> constant specified "in association with a data item, literal,
      *> or intermediate result" to the character positions of that
      *> literal (§2023:8.3.3.6.4 GR2 the same). So ALL "AB" opposite
      *> "ABAB" is "ABAB": F1 and F2 EQ (a relation of two literals is
      *> only warned, not refused); F3 EQ; F4 EQ (W1 is a data item);
      *> F5 NE ("ABAB" against a space repeated to four is "    ").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7005B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       MAIN-P.
           IF "ABAB" = ALL "AB" DISPLAY "F1 EQ" ELSE DISPLAY "F1 NE".
           IF ALL "AB" = "ABAB" DISPLAY "F2 EQ" ELSE DISPLAY "F2 NE".
           IF "AB" = ALL "AB" DISPLAY "F3 EQ" ELSE DISPLAY "F3 NE".
           IF W1 = ALL "AB" DISPLAY "F4 EQ" ELSE DISPLAY "F4 NE".
           IF "ABAB" = SPACE DISPLAY "F5 EQ" ELSE DISPLAY "F5 NE".
           STOP RUN.
