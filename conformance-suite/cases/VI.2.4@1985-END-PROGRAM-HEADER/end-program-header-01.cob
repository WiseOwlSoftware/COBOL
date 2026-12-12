      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_2_4_2
      *> rules: [1985-FMT-VI.2.4.2]
      *> accept: [85]
      *>---
      *> §1985:VI.2.4.2 (END PROGRAM HEADER), the general format
      *> "END PROGRAM program-name.", ends each of two separately
      *> compiled programs below. The program must translate and run at
      *> 85 (kb/Work PB5740: a general format is witnessed by an accepted
      *> case, never by refusals alone). §1985:VI.2.4.4 GR2: the next
      *> source statement after a program its end program header
      *> terminates "must be the Identification Division header of a
      *> program to be compiled separately", which ENDPGM2 is; ENDPGM1
      *> CALLs it, so the run prints FIRST BEGIN, SECOND, FIRST END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDPGM1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "FIRST BEGIN".
           CALL "ENDPGM2".
           DISPLAY "FIRST END".
           EXIT PROGRAM.
       END PROGRAM ENDPGM1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDPGM2.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "SECOND".
           EXIT PROGRAM.
       END PROGRAM ENDPGM2.
      *>--- test
      *> id: 1985-GR-VI_2_4_4-2
      *> rules: [1985-GR-VI.2.4.4-2]
      *> portable: unverified
      *>---
      *> §1985:VI.2.4.4 GR2 (END PROGRAM HEADER). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PROG1.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "HELLO".
000600     STOP RUN.
000700 END PROGRAM PROG1.
000800     DISPLAY "EXTRA".
