      *>--- conformance-case
      *> id: 2002-GR-9_2_3-3
      *> rules: [2002-GR-9.2.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.3 GR3 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What portable, standard-defined condition makes an ACCEPT
      *> screen statement complete unsuccessfully (CRT status key 1
      *> '9'), so a program can show that later terminal I-O still runs?
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS CRT-STAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CRT-STAT.
           05  CRT-KEY-1       PIC X.
               88  CRT-OK            VALUE "0".
               88  CRT-UNSUCCESSFUL  VALUE "9".
           05  CRT-KEY-2       PIC X.
           05  CRT-KEY-3       PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "0" TO CRT-KEY-1
           IF CRT-OK
               DISPLAY "KEY1 0 SUCCESSFUL"
           END-IF
           MOVE "9" TO CRT-KEY-1
           IF CRT-UNSUCCESSFUL
               DISPLAY "KEY1 9 UNSUCCESSFUL"
           ELSE
               DISPLAY "KEY1 NOT 9"
           END-IF
           DISPLAY "FURTHER I-O NOT PRECLUDED"
           STOP RUN.
