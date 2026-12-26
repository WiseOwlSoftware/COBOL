      *>--- conformance-case
      *> id: pb1705_debugging_lines_per_unit
      *> rules: [1985-GR-VI.4.3.4-1, 1985-GR-VI.4.3.4-5,
      *>    2002-GR-12.2.4.3-1, 2002-GR-12.2.4.3-5, 2002-GR-12.2.3-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB1705 (owner decision R56), PB1088.
      *> §1985:VI.4.3.4 GR1: "All clauses of the SOURCE-COMPUTER
      *> paragraph apply to the program in which they are explicitly or
      *> implicitly specified and to any program contained within that
      *> program." GR5: without the clause debugging lines are comment
      *> lines, if "the program is not contained within a program
      *> including a WITH DEBUGGING MODE clause". §2002:12.2.4.3 GR1 and
      *> GR5 say the same of source units.
      *> PB1705B has the clause: its debugging line runs. PB1705C is
      *> contained in it and can have no configuration section of its
      *> own: its debugging line runs too, and so does the one of
      *> PB1705E, which is contained in PB1705C. PB1705D is a separate program
      *> without the clause: its debugging line is a comment.
      *> Fails if INNER-DEBUG is missing (a compiler that looks at the
      *> program's own configuration section only), if INNER2-DEBUG is
      *> (one that looks at the directly containing program only), or if SIBLING-DEBUG
      *> is there (one that keeps the clause for the later programs of
      *> the source).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1705B.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
000600 PROCEDURE DIVISION.
000700 P-MAIN.
000800     DISPLAY "MAIN".
000900D    DISPLAY "MAIN-DEBUG".
001000     CALL "PB1705C".
001100     CALL "PB1705D".
001200     STOP RUN.
001300 IDENTIFICATION DIVISION.
001400 PROGRAM-ID. PB1705C.
001500 PROCEDURE DIVISION.
001600 P-INNER.
001700     DISPLAY "INNER".
001800D    DISPLAY "INNER-DEBUG".
001850     CALL "PB1705E".
001900     EXIT PROGRAM.
001910 IDENTIFICATION DIVISION.
001920 PROGRAM-ID. PB1705E.
001930 PROCEDURE DIVISION.
001940 P-INNER2.
001950     DISPLAY "INNER2".
001960D    DISPLAY "INNER2-DEBUG".
001970     EXIT PROGRAM.
001980 END PROGRAM PB1705E.
002000 END PROGRAM PB1705C.
002100 END PROGRAM PB1705B.
002200 IDENTIFICATION DIVISION.
002300 PROGRAM-ID. PB1705D.
002400 PROCEDURE DIVISION.
002500 P-SIB.
002600     DISPLAY "SIBLING".
002700D    DISPLAY "SIBLING-DEBUG".
002800     EXIT PROGRAM.
002900 END PROGRAM PB1705D.
