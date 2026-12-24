      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_58
      *> rules: [2014-GR-B.3.1-T1.58]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 58 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R58A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XµʰʱʲʳʴʵʶʷʸʻʼʽʾʿˀˁːˑˠZ PIC X VALUE "Y".
       01 A1Xˡˢˣˤˮͺՙι‿⁀ℂℇℊℋℌℍℎℏℐℑZ PIC X VALUE "Y".
       01 A2XℒℓℕℙℚℛℜℝℤΩℨKÅℬℭℯℰℱℳℴZ PIC X VALUE "Y".
       01 A3XℵℶℷℸℹⅠⅡⅢⅣⅤⅥⅦⅧⅨⅩⅪⅫⅬⅭⅮZ PIC X VALUE "Y".
       01 A4XⅯⅰⅱⅲⅳⅴⅵⅶⅷⅸⅹⅺⅻⅼⅽⅾⅿↀↁↂZ PIC X VALUE "Y".
       01 A5XↃ々〆〇〡〢〣〤〥〦〧〨〩〸〹〺Z PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XµʰʱʲʳʴʵʶʷʸʻʼʽʾʿˀˁːˑˠZ
           IF A0XµʰʱʲʳʴʵʶʷʸʻʼʽʾʿˀˁːˑˠZ = "N"
               AND A5XↃ々〆〇〡〢〣〤〥〦〧〨〩〸〹〺Z = "Y"
               DISPLAY "ROW 58 OK"
           END-IF.
           STOP RUN.
