      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_2_3_1
      *> rules: [1985-FMT-VI.2.3.1]
      *> accept: [85]
      *>---
      *> §1985:VI.2.3.1 (STRUCTURE). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the audit's
      *> draft, confirmed by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STRUCT.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "STRUCTURE OK".
000600     EXIT PROGRAM.
       END PROGRAM STRUCT.
      *>--- test
      *> id: 1985-GR-VI_2_3_3-1
      *> rules: [1985-GR-VI.2.3.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.2.3.3 GR1 (STRUCTURE). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVEND.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           DISPLAY W.
           EXIT PROGRAM.
       END PROGRAM DIVEND.
      *>--- test
      *> id: 1985-GR-VI_2_3_3-2
      *> rules: [1985-GR-VI.2.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.2.3.3 GR2 (STRUCTURE). A refusal: the rule forbids
      *> line 2 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL2793 there; a compiler that accepts it fails. Placed from
      *> written and run by the triage of the drafts that did not match
      *> (a suspect draft corrected) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGA.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A".
           STOP RUN.
      *END PROGRAM PROGA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGB.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "B".
           EXIT PROGRAM.
      *>--- test
      *> id: g85_f05_01
      *> rules: [1985-GR-VI.2.3.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.2.3.3 GR2 - a sequence of three separately compiled
      *> programs in one source: the first two are terminated by an end
      *> program header, the LAST omits it ("except for the last program
      *> in the sequence"); §1985:VI.2.2 ends that one at the absence of
      *> further lines. Each program keeps its own W, so the calls return
      *> to a main whose W is still "MAIN". A compiler that refuses the
      *> header-less last program, or runs the sequence as one program,
      *> fails to translate or prints other lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0501.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(6) VALUE "MAIN".
       PROCEDURE DIVISION.
       P1.
           DISPLAY W "START".
           CALL "G85F05S1".
           CALL "G85F05S2".
           DISPLAY W "END".
           EXIT PROGRAM.
       END PROGRAM G85F0501.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F05S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       P1.
           DISPLAY W.
           EXIT PROGRAM.
       END PROGRAM G85F05S1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F05S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(6) VALUE "LAST-P".
       PROCEDURE DIVISION.
       P1.
           DISPLAY W.
           EXIT PROGRAM.
       END PROGRAM G85F05S2.
      *>--- test
      *> id: 1985-SR-VI_2_3_2-1
      *> rules: [1985-SR-VI.2.3.2-1]
      *> accept: [85]
      *>---
      *> §1985:VI.2.3.2 SR1 (STRUCTURE). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SR1TEST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 PROCEDURE DIVISION.
000600 MAIN-PARA.
000700     DISPLAY "STRUCTURE OK".
000800     EXIT PROGRAM.
000900 END PROGRAM SR1TEST.
