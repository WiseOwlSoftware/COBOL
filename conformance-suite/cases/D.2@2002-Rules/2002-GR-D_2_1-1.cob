      *>--- conformance-case
      *> id: 2002-GR-D_2_1-1
      *> rules: [2002-GR-D.2.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: The literals N"ÀÉ" and N"àé" need À, É, à and é
      *> in the national character set, and a source encoding that maps
      *> them; both are implementor-specified. LOWER-CASE and UPPER-CASE
      *> (15.45.3, 15.78.3) replace only letters that have a
      *> corresponding letter of the other case in that set. Annex D
      *> governs case folding of user-defined words, not these
      *> functions. GnuCOBOL (national literals 'unfinished') prints NG.
      *> §2002:D.2.1 GR1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from the confirmation
      *> pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CASEMAP.
000300 PROCEDURE DIVISION.
000400     IF FUNCTION LOWER-CASE(N"ÀÉ") = N"àé"
000500        AND FUNCTION UPPER-CASE(N"àé") = N"ÀÉ"
000600         DISPLAY "OK"
000700     ELSE
000800         DISPLAY "NG"
000900     END-IF.
001000     STOP RUN.
