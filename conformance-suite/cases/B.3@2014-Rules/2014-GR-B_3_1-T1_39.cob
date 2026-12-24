      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_39
      *> rules: [2014-GR-B.3.1-T1.39]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 39 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R39A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XကခဂဃငစဆဇဈဉညဋဌဍဎဏတထဒဓZ PIC X VALUE "Y".
       01 A1XနပဖဗဘမယရလဝသဟဠအဣဤဥဦဧဩZ PIC X VALUE "Y".
       01 A2XဪၐၑၒၓၔၕZ PIC X VALUE "Y".
       01 ကF0 PIC X VALUE "Y".
       01 L0အ PIC X VALUE "Y".
       01 ဣF1 PIC X VALUE "Y".
       01 L1ဧ PIC X VALUE "Y".
       01 ဩF2 PIC X VALUE "Y".
       01 L2ဪ PIC X VALUE "Y".
       01 ၐF3 PIC X VALUE "Y".
       01 L3ၕ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XကခဂဃငစဆဇဈဉညဋဌဍဎဏတထဒဓZ
           IF A0XကခဂဃငစဆဇဈဉညဋဌဍဎဏတထဒဓZ = "N" AND L3ၕ = "Y"
               DISPLAY "ROW 39 OK"
           END-IF.
           STOP RUN.
