      *>--- conformance-case
      *> id: seven_numeric_usages_without_picture
      *> rules: [2002-GR-8.5.2.9-2]
      *> accept: [2002]
      *> requires: [A.3-16, A.3-22]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.9 item 2: "An elementary data item described
      *> with one of the following usages: binary-char, binary-short,
      *> binary-long, binary-double, float-short, float-long, or
      *> float-extended" is of category numeric.
      *> Each operand of an ADD statement shall be a numeric data
      *> item. The seven values are the powers of two from 1 to 64,
      *> so the sum 127 has each of them once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BC USAGE BINARY-CHAR.
       01 BS USAGE BINARY-SHORT.
       01 BL USAGE BINARY-LONG.
       01 BD USAGE BINARY-DOUBLE.
       01 FS USAGE FLOAT-SHORT.
       01 FL USAGE FLOAT-LONG.
       01 FE USAGE FLOAT-EXTENDED.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       M-P.
           MOVE 1 TO BC
           MOVE 2 TO BS
           MOVE 4 TO BL
           MOVE 8 TO BD
           MOVE 16 TO FS
           MOVE 32 TO FL
           MOVE 64 TO FE
           ADD BC BS BL BD FS FL FE GIVING E
           DISPLAY E
           IF BC IS NUMERIC AND BS IS NUMERIC AND BL IS NUMERIC
             AND BD IS NUMERIC AND FS IS NUMERIC AND FL IS NUMERIC
             AND FE IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF
           STOP RUN.
