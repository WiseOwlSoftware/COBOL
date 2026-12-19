      *>--- conformance-case
      *> id: GR-7_3_8_4_4-2
      *> rules: [GR-7.3.8.4.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.8.4.4 GR2 (Defined condition). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DEFCOND.
000300 PROCEDURE DIVISION.
000400 >>DEFINE ALPHA AS 1
000500 >>DEFINE GAMMA AS 2
000600 >>DEFINE GAMMA AS OFF
000700 >>IF BETA IS NOT DEFINED
000800     DISPLAY "BETA NOT DEFINED"
000900 >>ELSE
001000     DISPLAY "BETA DEFINED"
001100 >>END-IF
001200 >>IF ALPHA IS NOT DEFINED
001300     DISPLAY "ALPHA NOT DEFINED"
001400 >>ELSE
001500     DISPLAY "ALPHA DEFINED"
001600 >>END-IF
001700 >>IF GAMMA IS NOT DEFINED
001800     DISPLAY "GAMMA NOT DEFINED"
001900 >>ELSE
002000     DISPLAY "GAMMA DEFINED"
002100 >>END-IF
002200     STOP RUN.
