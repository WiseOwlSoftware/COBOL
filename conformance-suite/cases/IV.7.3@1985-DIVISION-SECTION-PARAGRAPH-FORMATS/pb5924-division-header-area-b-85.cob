      *>--- conformance-case
      *> id: pb5924-division-header-area-b-85
      *> rules: [1985-SR-IV.7.3.1-p1, 1985-SR-IV.7.2-p5,
      *>    1985-SR-IV.7.2-p9]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-division-header-area-b-85-control
      *>---
      *> kb/Work PB5924. §1985:IV.7.3.1 (cite.py: OK):
      *> "The division header must start in area A"
      *> PROCEDURE DIVISION beginning in column 12 (area B) is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVB.
<<         PROCEDURE DIVISION.
       P1.
           DISPLAY "DIVB".
           STOP RUN.
