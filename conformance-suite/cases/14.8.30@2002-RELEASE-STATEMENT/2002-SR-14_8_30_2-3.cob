      *>--- conformance-case
      *> id: 2002-SR-14_8_30_2-3
      *> rules: [2002-SR-14.8.30.2-3, 2014-SR-14.9.30.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.30.2 SR3 (RELEASE statement). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RELTST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SFILE ASSIGN TO "SORTWK".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 SD  SFILE.
001000 01  SREC PIC A(4).
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     SORT SFILE ON ASCENDING KEY SREC
001400         INPUT PROCEDURE IS IN-PROC
001500         OUTPUT PROCEDURE IS OUT-PROC.
001600     STOP RUN.
001700 IN-PROC.
001800     RELEASE SREC FROM 1234.
001900 OUT-PROC.
002000     RETURN SFILE AT END CONTINUE END-RETURN.
