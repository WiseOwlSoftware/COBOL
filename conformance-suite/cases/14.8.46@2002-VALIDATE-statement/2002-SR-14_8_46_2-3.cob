      *>--- conformance-case
      *> id: 2002-SR-14_8_46_2-3
      *> rules: [2002-SR-14.8.46.2-3, 2014-SR-14.9.46.2-3]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.2 SR3 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-REC.
           05  IN-NUM      PIC 9(3).
       01  STATUS-ITEMS.
           05  ST-ERR      PIC X VALUE SPACE
               VALIDATE-STATUS IS "E" WHEN ERROR FOR IN-NUM.
           05  ST-OK       PIC X VALUE SPACE
               VALIDATE-STATUS IS "K" WHEN NO ERROR FOR IN-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "12A" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "BAD " ST-ERR
           MOVE "123" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "GOOD " ST-OK
           STOP RUN.
