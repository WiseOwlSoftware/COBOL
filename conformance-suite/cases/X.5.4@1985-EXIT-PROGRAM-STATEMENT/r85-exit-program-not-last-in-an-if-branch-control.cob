      *>--- conformance-case
      *> id: r85-exit-program-not-last-in-an-if-branch-control
      *> rules: [1985-SR-X.5.4.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-exit-program-not-last-in-an-if-branch: EXIT
      *> PROGRAM is the last statement of the branch. The program is
      *> not under the control of a calling program, so EXIT PROGRAM
      *> passes control to the next executable statement (§1985:X.5.4.4
      *> GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R10EXIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           IF F = "Y"
               DISPLAY "BRANCH"
               EXIT PROGRAM
           END-IF.
           DISPLAY "END".
           STOP RUN.
