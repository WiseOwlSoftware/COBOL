      *>--- conformance-case
      *> id: g2lct02-linage-counter-move-receiving
      *> rules: [2002-SR-8.4.2.13.2-2, SR-8.4.3.14.3-2,
      *>    2014-SR-8.4.2.14.2-2]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2lct02-linage-counter-move-receiving-control
      *>---
      *> §2002:8.4.2.13.2 SR2 - "The LINAGE-COUNTER identifier shall not
      *> be referenced as a receiving operand." Here it is
      *> a MOVE receiving operand, unqualified
      *> (the format admits IN/OF file-name-1, §2002:8.4.2.13.1).
      *> §2002:13.16.32.3 GR7b agrees: "only the input-output control
      *> system may change the value of LINAGE-COUNTER". Everything else
      *> is legal (the same references as sending operands are accepted
      *> in g2lct01), so the refusal is expected on the MOVE line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "G2LCT02.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 20 LINES.
       01  LREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
<<         MOVE 1 TO LINAGE-COUNTER.
           CLOSE LPF.
           STOP RUN.
