      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p5
      *> rules: [2002-SR-8.4.5.3-p5, 2014-SR-8.4.5.3-p5,
      *>    2014-SR-8.4.5.3-p1, SR-8.4.6.4-p5, SR-8.4.6.4-p1,
      *>    2002-SR-8.4.5.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.3 p5 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:8.4.6.4 p5 is the same rule. Fails if the class-name of
      *> the containing program is unknown in the contained one.
000100 IDENTIFICATION DIVISION.
000200 CLASS-ID. FOO.
000300 END CLASS FOO.
000400 IDENTIFICATION DIVISION.
000500 PROGRAM-ID. OUTER.
000600 ENVIRONMENT DIVISION.
000700 CONFIGURATION SECTION.
000800 REPOSITORY.
000900     CLASS FOO.
001000 PROCEDURE DIVISION.
001100     CALL "INNER"
001200     STOP RUN.
001300 IDENTIFICATION DIVISION.
001400 PROGRAM-ID. INNER.
001500 DATA DIVISION.
001600 WORKING-STORAGE SECTION.
001700 01 OBJ USAGE OBJECT REFERENCE FOO.
001800 PROCEDURE DIVISION.
001900     SET OBJ TO NULL
002000     IF OBJ = NULL
002100         DISPLAY "NESTED USE OK"
002200     END-IF
002300     EXIT PROGRAM.
002400 END PROGRAM INNER.
002500 END PROGRAM OUTER.
