      *>--- conformance-case
      *> id: perform-varying-after-operands-85-control
      *> rules: [1985-SR-VI.6.21.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of perform-varying-after-item-alphanumeric-85,
      *> perform-varying-after-from-alphanumeric-85 and
      *> perform-varying-after-by-alphanumeric-85: every identifier of
      *> the statement is a numeric elementary item. N and J are each 1
      *> and 2, so P is performed 4 times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85PAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
           88  E VALUE 3.
       01  J PIC 9 VALUE 0.
       01  X PIC X VALUE "1".
       01  C PIC 9 VALUE 0.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM P VARYING N FROM 1 BY 1 UNTIL E AFTER J FROM 1 BY 1
               UNTIL J = 3.
           MOVE C TO C-E.
           DISPLAY C-E.
           STOP RUN.
       P.
           ADD 1 TO C.
