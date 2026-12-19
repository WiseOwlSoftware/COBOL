      *>--- conformance-case
      *> id: FMT-8_4_3_5_2
      *> rules: [FMT-8.4.3.5.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.5.2 (Object-view). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OBJVIEW.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 REF-1 USAGE OBJECT REFERENCE.
000600 01 REF-2 USAGE OBJECT REFERENCE.
000700 PROCEDURE DIVISION.
000800     SET REF-1 TO NULL
000900     SET REF-2 TO REF-1 AS UNIVERSAL
001000     IF REF-2 = NULL
001100         DISPLAY "NULL VIEW"
001200     ELSE
001300         DISPLAY "NOT NULL"
001400     END-IF
001500     DISPLAY "DONE"
001600     STOP RUN.
