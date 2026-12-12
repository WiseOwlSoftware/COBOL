      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_7_2-p3
      *> rules: [1985-GR-VI.7.2-p3]
      *> accept: [85]
      *>---
      *> §1985:VI.7.2 p3 (DEBUGGING IN THE NUCLEUS MODULE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       REPLACE ==XMODE== BY ==WITH DEBUGGING MODE==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P03RPL.
      * 1985 VI.7.2 p3: the presence of WITH DEBUGGING MODE is decided
      * after REPLACE: XMODE becomes the clause, so the D line runs.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ XMODE.
       OBJECT-COMPUTER. XYZ.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "DEBUG LINE COMPILED".
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM P03RPL.
      *>--- test
      *> id: 1985-GR-VI_7_3-p1
      *> rules: [1985-GR-VI.7.3-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.7.3 p1 (DEBUGGING IN THE NUCLEUS MODULE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P04BPAD.
      * 1985 VI.7.3 p1: a debugging line of spaces from margin A to
      * margin R is a blank line, so it may stand before OBJECT-COMPUTER
      * where a debugging line with text may not (VI.7.3 p5).
      D                                                                 
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ WITH DEBUGGING MODE.
       OBJECT-COMPUTER. XYZ.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BLANK DEBUG LINE ACCEPTED".
           EXIT PROGRAM.
       END PROGRAM P04BPAD.
      *>--- test
      *> id: pb5924-debug-line-both-ways-runs-85
      *> rules: [1985-SR-VI.7.3-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.7.3 (cite.py: OK): "a syntactically correct program is formed with or without the debugging lines"
      *> A debugging line that is a complete statement either way compiles;
      *> without the mode it is a comment line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGOK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ.
       OBJECT-COMPUTER. XYZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "DEBUG ONLY".
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM DBGOK.
      *>--- test
      *> id: pb5924-debug-line-not-source-syntax-85
      *> rules: [1985-SR-VI.7.3-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.7.3 (cite.py: OK): "a syntactically correct program is formed with or without the debugging lines"
      *> No WITH DEBUGGING MODE: a debugging line that is not COBOL syntax when
      *> taken as source makes the program nonconforming; refused at 85.
      *> Refused COBOL7061 since PB5990.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGBAD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ.
       OBJECT-COMPUTER. XYZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    ADD TO GIVING.
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_7_3-p4
      *> rules: [1985-SR-VI.7.3-p4]
      *> accept: [85]
      *>---
      *> §1985:VI.7.3 p4 (DEBUGGING IN THE NUCLEUS MODULE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P05SUC.
      * 1985 VI.7.3 p4: successive debugging lines are allowed; with
      * the mode on all three run, the last statement spans two.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ WITH DEBUGGING MODE.
       OBJECT-COMPUTER. XYZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  A-E PIC X.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "START".
      D    DISPLAY "D1".
      D    DISPLAY "D2".
      D    ADD 1
      D        TO A.
           MOVE A TO A-E
           DISPLAY "A=" A-E.
           EXIT PROGRAM.
       END PROGRAM P05SUC.
