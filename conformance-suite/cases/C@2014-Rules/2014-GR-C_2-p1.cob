      *>--- conformance-case
      *> id: 2014-GR-C_2-p1
      *> rules: [2014-GR-C.2-p1, 2014-GR-B.3.1-T1.4]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:C.2 p1 (?). An output test: the program must translate
      *> and run at 2014 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> inventory-2014 r3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I0ĀĀE PIC X VALUE "Y".
       01 I1ŸŸE PIC X VALUE "Y".
       01 I2ǄǄE PIC X VALUE "Y".
       01 I3ȲȲE PIC X VALUE "Y".
       01 I4ΆΆE PIC X VALUE "Y".
       01 I5ϮϮE PIC X VALUE "Y".
       01 I6ЀЀE PIC X VALUE "Y".
       01 I7ӸӸE PIC X VALUE "Y".
       01 I8ԱԱE PIC X VALUE "Y".
       01 I9ՖՖE PIC X VALUE "Y".
       01 I10ḀḀE PIC X VALUE "Y".
       01 I11ỸỸE PIC X VALUE "Y".
       01 I12ἈἈE PIC X VALUE "Y".
       01 I13ᾈᾈE PIC X VALUE "Y".
       01 I14ῼῼE PIC X VALUE "Y".
       01 I15ΩΩE PIC X VALUE "Y".
       01 I16ÅÅE PIC X VALUE "Y".
       01 I17ⅠⅠE PIC X VALUE "Y".
       01 I18ⅯⅯE PIC X VALUE "Y".
       01 I19ǶǶE PIC X VALUE "Y".
       01 I20ǷǷE PIC X VALUE "Y".
       01 I21ǸǸE PIC X VALUE "Y".
       01 I22ȘȘE PIC X VALUE "Y".
       01 I23ȚȚE PIC X VALUE "Y".
       01 I24ȜȜE PIC X VALUE "Y".
       01 I25ȞȞE PIC X VALUE "Y".
       01 I26ȢȢE PIC X VALUE "Y".
       01 I27ȤȤE PIC X VALUE "Y".
       01 I28ȦȦE PIC X VALUE "Y".
       01 I29ȨȨE PIC X VALUE "Y".
       01 I30ȪȪE PIC X VALUE "Y".
       01 I31ȬȬE PIC X VALUE "Y".
       01 I32ȮȮE PIC X VALUE "Y".
       01 I33ȰȰE PIC X VALUE "Y".
       01 I34ϚϚE PIC X VALUE "Y".
       01 I35ϜϜE PIC X VALUE "Y".
       01 I36ϞϞE PIC X VALUE "Y".
       01 I37ϠϠE PIC X VALUE "Y".
       01 I38ЍЍE PIC X VALUE "Y".
       01 I39ҌҌE PIC X VALUE "Y".
       01 I40ҎҎE PIC X VALUE "Y".
       01 I41ӬӬE PIC X VALUE "Y".
       01 I42ՔՔE PIC X VALUE "Y".
       01 I43ՕՕE PIC X VALUE "Y".
       01 I44ⅡⅡE PIC X VALUE "Y".
       01 I45ⅢⅢE PIC X VALUE "Y".
       01 I46ⅣⅣE PIC X VALUE "Y".
       01 I47ⅤⅤE PIC X VALUE "Y".
       01 I48ⅥⅥE PIC X VALUE "Y".
       01 I49ⅦⅦE PIC X VALUE "Y".
       01 I50ⅧⅧE PIC X VALUE "Y".
       01 I51ⅨⅨE PIC X VALUE "Y".
       01 I52ⅩⅩE PIC X VALUE "Y".
       01 I53ⅪⅪE PIC X VALUE "Y".
       01 I54ⅫⅫE PIC X VALUE "Y".
       01 I55ⅬⅬE PIC X VALUE "Y".
       01 I56ⅭⅭE PIC X VALUE "Y".
       01 I57ⅮⅮE PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           IF i0āāe NOT = "Y" DISPLAY "BAD 0".
           IF i1ÿÿe NOT = "Y" DISPLAY "BAD 1".
           IF i2ǆǆe NOT = "Y" DISPLAY "BAD 2".
           IF i3ȳȳe NOT = "Y" DISPLAY "BAD 3".
           IF i4άάe NOT = "Y" DISPLAY "BAD 4".
           IF i5ϯϯe NOT = "Y" DISPLAY "BAD 5".
           IF i6ѐѐe NOT = "Y" DISPLAY "BAD 6".
           IF i7ӹӹe NOT = "Y" DISPLAY "BAD 7".
           IF i8աաe NOT = "Y" DISPLAY "BAD 8".
           IF i9ֆֆe NOT = "Y" DISPLAY "BAD 9".
           IF i10ḁḁe NOT = "Y" DISPLAY "BAD 10".
           IF i11ỹỹe NOT = "Y" DISPLAY "BAD 11".
           IF i12ἀἀe NOT = "Y" DISPLAY "BAD 12".
           IF i13ᾀᾀe NOT = "Y" DISPLAY "BAD 13".
           IF i14ῳῳe NOT = "Y" DISPLAY "BAD 14".
           IF i15ωωe NOT = "Y" DISPLAY "BAD 15".
           IF i16ååe NOT = "Y" DISPLAY "BAD 16".
           IF i17ⅰⅰe NOT = "Y" DISPLAY "BAD 17".
           IF i18ⅿⅿe NOT = "Y" DISPLAY "BAD 18".
           IF i19ƕƕe NOT = "Y" DISPLAY "BAD 19".
           IF i20ƿƿe NOT = "Y" DISPLAY "BAD 20".
           IF i21ǹǹe NOT = "Y" DISPLAY "BAD 21".
           IF i22șșe NOT = "Y" DISPLAY "BAD 22".
           IF i23țțe NOT = "Y" DISPLAY "BAD 23".
           IF i24ȝȝe NOT = "Y" DISPLAY "BAD 24".
           IF i25ȟȟe NOT = "Y" DISPLAY "BAD 25".
           IF i26ȣȣe NOT = "Y" DISPLAY "BAD 26".
           IF i27ȥȥe NOT = "Y" DISPLAY "BAD 27".
           IF i28ȧȧe NOT = "Y" DISPLAY "BAD 28".
           IF i29ȩȩe NOT = "Y" DISPLAY "BAD 29".
           IF i30ȫȫe NOT = "Y" DISPLAY "BAD 30".
           IF i31ȭȭe NOT = "Y" DISPLAY "BAD 31".
           IF i32ȯȯe NOT = "Y" DISPLAY "BAD 32".
           IF i33ȱȱe NOT = "Y" DISPLAY "BAD 33".
           IF i34ϛϛe NOT = "Y" DISPLAY "BAD 34".
           IF i35ϝϝe NOT = "Y" DISPLAY "BAD 35".
           IF i36ϟϟe NOT = "Y" DISPLAY "BAD 36".
           IF i37ϡϡe NOT = "Y" DISPLAY "BAD 37".
           IF i38ѝѝe NOT = "Y" DISPLAY "BAD 38".
           IF i39ҍҍe NOT = "Y" DISPLAY "BAD 39".
           IF i40ҏҏe NOT = "Y" DISPLAY "BAD 40".
           IF i41ӭӭe NOT = "Y" DISPLAY "BAD 41".
           IF i42քքe NOT = "Y" DISPLAY "BAD 42".
           IF i43օօe NOT = "Y" DISPLAY "BAD 43".
           IF i44ⅱⅱe NOT = "Y" DISPLAY "BAD 44".
           IF i45ⅲⅲe NOT = "Y" DISPLAY "BAD 45".
           IF i46ⅳⅳe NOT = "Y" DISPLAY "BAD 46".
           IF i47ⅴⅴe NOT = "Y" DISPLAY "BAD 47".
           IF i48ⅵⅵe NOT = "Y" DISPLAY "BAD 48".
           IF i49ⅶⅶe NOT = "Y" DISPLAY "BAD 49".
           IF i50ⅷⅷe NOT = "Y" DISPLAY "BAD 50".
           IF i51ⅸⅸe NOT = "Y" DISPLAY "BAD 51".
           IF i52ⅹⅹe NOT = "Y" DISPLAY "BAD 52".
           IF i53ⅺⅺe NOT = "Y" DISPLAY "BAD 53".
           IF i54ⅻⅻe NOT = "Y" DISPLAY "BAD 54".
           IF i55ⅼⅼe NOT = "Y" DISPLAY "BAD 55".
           IF i56ⅽⅽe NOT = "Y" DISPLAY "BAD 56".
           IF i57ⅾⅾe NOT = "Y" DISPLAY "BAD 57".
           DISPLAY "PAIRS 58 OK".
           STOP RUN.
