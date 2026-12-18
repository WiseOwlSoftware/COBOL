      *>--- conformance-case
      *> id: 2002-GR-8_2-p6
      *> rules: [2002-GR-8.2-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p6 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETUDEF.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-DATE PIC X(8) VALUE "20020315".
000600 01 WS-FIRST PIC X(80).
000700 01 WS-SECOND PIC X(80).
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     SET LOCALE LC_ALL TO USER-DEFAULT
001100     MOVE FUNCTION LOCALE-DATE(WS-DATE) TO WS-FIRST
001200     SET LOCALE LC_TIME TO USER-DEFAULT
001300     MOVE FUNCTION LOCALE-DATE(WS-DATE) TO WS-SECOND
001400     IF WS-FIRST = WS-SECOND
001500         DISPLAY "SAME USER DEFAULT"
001600     ELSE
001700         DISPLAY "DIFFERENT"
001800     END-IF
001900     STOP RUN.
