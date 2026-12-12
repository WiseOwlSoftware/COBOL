      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_4_1-p1
      *> rules: [1985-GR-VI.4.1-p1, 1985-GR-VI.5.1-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.4.1 p1; §1985:VI.5.1 p1 (ENVIRONMENT DIVISION IN THE
      *> NUCLEUS MODULE). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-09.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-09 probe: no Environment and no Data Division (VI.4.1, VI.5.1:
      * each optional). Expect: accepted, DISPLAYs MIN-OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S09MIN.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MIN-OK".
           EXIT PROGRAM.
       END PROGRAM S09MIN.
      *>--- test
      *> id: pb5924-cfg-contained-85
      *> rules: [1985-SR-VI.4.2-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.4.2 (cite.py: OK): "The Configuration
      *> Section must not be stated in a program which is contained
      *> directly or indirectly within another program"
      *> A program contained within another (here two levels deep)
      *> states a Configuration Section: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59241.
       PROCEDURE DIVISION.
       P0.
           CALL "PB5924M".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924M.
       PROCEDURE DIVISION.
       P1.
           CALL "PB5924I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM PB5924I.
       END PROGRAM PB5924M.
       END PROGRAM PB59241.
      *>--- test
      *> id: pb5924-cfg-container-only-85
      *> rules: [1985-SR-VI.4.2-p3]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.4.2 (cite.py: OK): "The Configuration
      *> Section must not be stated in a program which is contained
      *> directly or indirectly within another program"
      *> Only the outermost program states a Configuration Section; the
      *> contained program states none: compiles and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59242.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. WISEOWL.
       PROCEDURE DIVISION.
       P0.
           CALL "PB5924J".
           DISPLAY "OUTER".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924J.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM PB5924J.
       END PROGRAM PB59242.
