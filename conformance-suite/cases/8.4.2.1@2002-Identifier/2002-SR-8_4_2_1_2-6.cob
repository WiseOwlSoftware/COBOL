      *>--- conformance-case
      *> id: 2002-SR-8_4_2_1_2-6
      *> rules: [2002-SR-8.4.2.1.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.1.2 SR6 (Identifier). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OVIEW.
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
001500     STOP RUN.
