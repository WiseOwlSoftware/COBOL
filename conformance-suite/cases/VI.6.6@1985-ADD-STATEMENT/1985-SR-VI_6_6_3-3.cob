      *>--- conformance-case
      *> id: 1985-SR-VI_6_6_3-3
      *> rules: [1985-SR-VI.6.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_6_3-3-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR3: the composite of operands shall not contain
      *> more than 18 digits. Format 1: A has 10 integer digits and B 9
      *> decimal places. The control writes 8. Fails if the marked line
      *> is accepted in silence.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ADDCMP.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  A PIC 9(10) VALUE 1.
000700 01  B PIC V9(9) VALUE 0.
000800 01  C PIC 9(9) VALUE 1.
000900 PROCEDURE DIVISION.
001000 P1.
<<1100     ADD A TO B.
001200     STOP RUN.
