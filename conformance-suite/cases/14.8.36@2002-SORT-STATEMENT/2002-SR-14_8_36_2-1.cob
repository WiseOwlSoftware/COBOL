      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-1
      *> rules: [2002-SR-14.8.36.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR1 (SORT statement). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2700 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTDCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INF ASSIGN TO "INF.DAT".
           SELECT OUTF ASSIGN TO "OUTF.DAT".
           SELECT SRT ASSIGN TO "SRT.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD INF.
       01 IN-REC PIC X(10).
       FD OUTF.
       01 OUT-REC PIC X(10).
       SD SRT.
       01 SRT-REC.
          05 SK PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INF.
       ERR-PARA.
           SORT SRT ON ASCENDING KEY SK USING INF GIVING OUTF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
