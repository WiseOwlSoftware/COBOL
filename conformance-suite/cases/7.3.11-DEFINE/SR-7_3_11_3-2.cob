      *>--- conformance-case
      *> id: SR-7_3_11_3-2
      *> rules: [SR-7.3.11.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.11.3 SR2 (DEFINE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DEFTEST.
000300 PROCEDURE DIVISION.
000400 >>DEFINE V AS 1
000500 >>DEFINE V AS 1
000600 >>IF V = 1
000700     DISPLAY "ONE"
000800 >>ELSE
000900     DISPLAY "NOT ONE"
001000 >>END-IF
001100 >>DEFINE V OFF
001200 >>IF V IS DEFINED
001300     DISPLAY "DEFINED"
001400 >>ELSE
001500     DISPLAY "UNDEFINED"
001600 >>END-IF
001700 >>DEFINE V AS 2
001800 >>IF V = 2
001900     DISPLAY "TWO"
002000 >>ELSE
002100     DISPLAY "NOT TWO"
002200 >>END-IF
002300     STOP RUN.
