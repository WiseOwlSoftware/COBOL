      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-2
      *> rules: [2002-SR-14.8.1.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.2 SR2 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ACCMNEM.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     CONSOLE IS IN-DEVICE.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-FLAG    PIC X VALUE "N".
001000 01  WS-IN      PIC X(10) VALUE "UNCHANGED".
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     IF WS-FLAG = "Y"
001400         ACCEPT WS-IN FROM IN-DEVICE
001500     END-IF
001600     DISPLAY "ACCEPT FROM MNEMONIC COMPILED"
001700     DISPLAY WS-IN
001800     STOP RUN.
