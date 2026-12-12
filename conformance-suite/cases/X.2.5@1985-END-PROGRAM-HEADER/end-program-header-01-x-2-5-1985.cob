      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_2_5_4-1
      *> rules: [1985-GR-X.2.5.4-1]
      *> portable: unverified
      *>---
      *> §1985:X.2.5.4 GR1 (END PROGRAM HEADER). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2793 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNER".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM INNER.
      *END PROGRAM OUTER.
      *>--- test
      *> id: g85_f05_02
      *> rules: [1985-GR-X.2.5.4-1, 1985-FMT-X.2.5.2]
      *> accept: [85]
      *>---
      *> Also the accepted witness of §1985:X.2.5.2, the general format
      *> END PROGRAM program-name.: each program below ends with one
      *> (kb/Work PB5740).
      *> §1985:X.2.5.4 GR1 - three levels of nesting, each program with
      *> its end program header: G85F0502 contains, G85F05M2 both is
      *> contained and contains, G85F05N2 is contained. Each program CALLs
      *> the program it directly contains. A compiler that misplaces a
      *> program's end, or refuses the headers, fails to translate or
      *> prints other lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0502.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OUTER BEGIN".
           CALL "G85F05M2".
           DISPLAY "OUTER END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F05M2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "MIDDLE BEGIN".
           CALL "G85F05N2".
           DISPLAY "MIDDLE END".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F05N2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM G85F05N2.
       END PROGRAM G85F05M2.
       END PROGRAM G85F0502.
      *>--- test
      *> id: 1985-GR-X_2_5_4-3
      *> rules: [1985-GR-X.2.5.4-3]
      *> accept: [85]
      *>---
      *> §1985:X.2.5.4 GR3 (END PROGRAM HEADER). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNER1".
           CALL "INNER2".
           DISPLAY "OUTER DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "INNER1".
           EXIT PROGRAM.
       END PROGRAM INNER1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER2.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "INNER2".
           EXIT PROGRAM.
       END PROGRAM INNER2.
       END PROGRAM OUTER.
      *>--- test
      *> id: 1985-GR-X_2_5_4-4
      *> rules: [1985-GR-X.2.5.4-4]
      *> accept: [85]
      *>---
      *> §1985:X.2.5.4 GR4 (END PROGRAM HEADER). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MAIN START".
           CALL "SUBPGM".
           DISPLAY "MAIN END".
           EXIT PROGRAM.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "IN SUBPGM".
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
      *>--- test
      *> id: 1985-SR-X_2_5_3-1
      *> rules: [1985-SR-X.2.5.3-1]
      *> portable: unverified
      *>---
      *> §1985:X.2.5.3 SR1 (END PROGRAM HEADER). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2793 there; a compiler that accepts it fails.
      *> Placed from written and run by the witness-drafting pass (a
      *> rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABCDEFGHIJKLMNOPQRSTUVWXYZ1234.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "END PROGRAM HEADER".
           STOP RUN.
       END PROGRAM ABCDEFGHIJKLMNOPQRSTUVWXYZ12345.
