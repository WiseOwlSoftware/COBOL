      *>--- conformance-case
      *> id: GR-8_8_4_11_3-p1
      *> rules: [GR-8.8.4.11.3-p1, FMT-8.8.4.10.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3. The lines tell AND before OR, NOT before
      *> AND, the parentheses that override them, AND before XOR and
      *> XOR before OR. An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds.
      *> Fails if OR, XOR, AND and NOT are taken in another order, or
      *> the parentheses are ignored: the line that has the wrong order
      *> shows the other letter.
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
           IF A = 1 XOR A = 1 AND A = 2
               DISPLAY "AND-XOR=T"
           ELSE DISPLAY "AND-XOR=F" END-IF.
           IF A = 1 OR A = 1 EXCLUSIVE-OR A = 1
               DISPLAY "XOR-OR=T"
           ELSE DISPLAY "XOR-OR=F" END-IF.
           STOP RUN.
