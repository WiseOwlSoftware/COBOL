      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-2
      *> rules: [2002-FMT-14.8.38.1, 2014-FMT-14.9.38.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.38.1, the STOP statement with the ERROR phrase and
      *> no STATUS phrase. The program compiles, and the statement ends
      *> the run unit: the paragraph after it does not run. A compiler
      *> that refuses the phrase, or that goes on, fails. The later
      *> text has the same format: §2014:14.9.38.1.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STOPERR.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "BEFORE STOP"
000600     STOP RUN WITH ERROR.
000700 OTHER-PARA.
000800     DISPLAY "NOT REACHED"
000900     STOP RUN.
