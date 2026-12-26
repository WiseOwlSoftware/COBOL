      *>--- conformance-case
      *> id: perform-varying-after-item-alphanumeric-85
      *> rules: [1985-SR-VI.6.21.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: perform-varying-after-operands-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.3 SR4: "Each identifier represents a numeric
      *> elementary item described in the Data Division." X, the item
      *> that the AFTER phrase varies, is alphanumeric.
      *> Fails if the operands of the TIMES and VARYING phrases alone are
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85PAI.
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
<<         PERFORM P VARYING N FROM 1 BY 1 UNTIL E AFTER X FROM 1 BY 1
               UNTIL X = "3".
           MOVE C TO C-E.
           DISPLAY C-E.
           STOP RUN.
       P.
           ADD 1 TO C.
