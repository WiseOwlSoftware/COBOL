      *>--- conformance-case
      *> id: GR-6_2_3_1-T1_2
      *> rules: [GR-6.2.3.1-T1.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.1: >> in the program-text area is the compiler
      *> directive indicator, with or without a space before the
      *> directive word. An output test: the DISPLAY lines of its .out
      *> are what the directives select.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DIRIND3.
000300 >>DEFINE CVAR AS 1
000400 PROCEDURE DIVISION.
000500 >> IF CVAR = 1
000600     DISPLAY "DIRECTIVE OK"
000700 >>ELSE
000800     DISPLAY "DIRECTIVE IGNORED"
000900 >> END-IF
001000     DISPLAY "END"
001100     STOP RUN.
