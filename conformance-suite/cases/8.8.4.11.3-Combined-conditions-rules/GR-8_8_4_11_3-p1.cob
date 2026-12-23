      *>--- conformance-case
      *> id: GR-8_8_4_11_3-p1
      *> rules: [GR-8.8.4.11.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.11.3. Three lines tell AND before OR, NOT before
      *> AND, and the parentheses that override them. An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF A = 1 OR A = 2 AND A = 3
               DISPLAY "AND-OR=T"
           ELSE DISPLAY "AND-OR=F" END-IF.
           IF NOT A = 1 AND A = 2
               DISPLAY "NOT-AND=T"
           ELSE DISPLAY "NOT-AND=F" END-IF.
           IF (A = 1 OR A = 2) AND A = 3
               DISPLAY "PAREN=T"
           ELSE DISPLAY "PAREN=F" END-IF.
           STOP RUN.
