      *>--- conformance-case
      *> id: pb1705_debugging_line_paragraph
      *> rules: []
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB1705 (owner decision R56) - a debugging line may
      *> begin a paragraph: the paragraph name stands in Area A of the
      *> D line (the NIST debug-module test DB101A writes
      *> DDEBUG-LINE-TEST-03-A. this way). Under WITH DEBUGGING MODE
      *> the line is source, so DBG-P exists and GO TO reaches it;
      *> the marker the lexer reads in front of the line is no program
      *> text, so the name is still the first thing on its line. The
      *> GO TO is a debugging line too: 1985 VI.7.3 asks the program
      *> to be correct with its debugging lines as comment lines as
      *> well, and a GO TO left without its target is no correct
      *> program (1985 IV.4.3.8: a reference uniquely identifies the
      *> resource; COBOL7061, kb/Work PB7393). Each leg can fail: a
      *> paragraph name judged "not at line start" is a parse error,
      *> a line kept as a comment leaves GO TO without its target.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1705G.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
000600 PROCEDURE DIVISION.
000700 MAIN-P.
000800     DISPLAY "A".
000900D    GO TO DBG-P.
001000 SKIPPED-P.
001100     DISPLAY "SKIPPED".
001200DDBG-P.    DISPLAY "DEBUG-PARAGRAPH".
001300     STOP RUN.
