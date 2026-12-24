      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_37
      *> rules: [2014-GR-B.3.1-T1.37]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 37 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R37A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XༀཀཁགགྷངཅཆཇཉཊཋཌཌྷཎཏཐདདྷནZ PIC X VALUE "Y".
       01 A1XཔཕབབྷམཙཚཛཛྷཝཞཟའཡརལཤཥསཧZ PIC X VALUE "Y".
       01 A2XཨཀྵཪྈྉྊྋZ PIC X VALUE "Y".
       01 ༀF0 PIC X VALUE "Y".
       01 L0ༀ PIC X VALUE "Y".
       01 ཀF1 PIC X VALUE "Y".
       01 L1ཇ PIC X VALUE "Y".
       01 ཉF2 PIC X VALUE "Y".
       01 L2ཪ PIC X VALUE "Y".
       01 ྈF3 PIC X VALUE "Y".
       01 L3ྋ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XༀཀཁགགྷངཅཆཇཉཊཋཌཌྷཎཏཐདདྷནZ
           IF A0XༀཀཁགགྷངཅཆཇཉཊཋཌཌྷཎཏཐདདྷནZ = "N" AND L3ྋ = "Y"
               DISPLAY "ROW 37 OK"
           END-IF.
           STOP RUN.
