      *>--- conformance-case
      *> id: pb7030_inspect_tallying_replacing_85
      *> rules: [1985-SR-VI.6.18.3-10, 1985-FMT-VI.6.18.2,
      *>    1985-GR-VI.6.18.4-8, 1985-SR-VI.6.18.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.4 GR17 - a format 3 INSPECT runs as a format 1
      *> (the TALLYING phrases) and then a format 2 (the REPLACING
      *> phrases) on the same item, each by GR7 and GR8: the BEFORE and
      *> AFTER phrases bound the part of the item that takes part (GR8b:
      *> up to the first occurrence of the INITIAL operand; GR8c: after
      *> it), LEADING counts or replaces a contiguous run from the start
      *> of the part (GR12b, GR15c), FIRST the first occurrence (GR15d).
      *> T starts at 0 each time; D is reset before each statement.
      *> S1 "ABXCYDEF12": 2 characters before the first X are tallied
      *> (T 2); the characters after the first Y become "-": ABXCY-----.
      *> S2 "AAXBAAYAAB": A between the first X and the first Y (BAA) is
      *> tallied twice and replaced: T 2, AAXB--YAAB.
      *> S3 "AAABAAAB": LEADING A is the three A at the start (3), ALL B
      *> counts both B (2): T 5; LEADING A becomes Q, the FIRST B +:
      *> QQQ+AAAB.
      *> S4 "ABCABCABC": ALL A before the first C is 1, ALL C after the
      *> first B is 3, T 4; those C become 9: AB9AB9AB9. The BEFORE and
      *> AFTER operands are data items. S5 "ABXDEF": ALL A is 1, and
      *> CHARACTERS BY a data item replaces the two characters before X:
      *> QQXDEF.
      *> SR10 - a format 4 CONVERTING names each character once in
      *> literal-4 (ABC): S6 "ABCABC" becomes xyzxyz and, BEFORE
      *> INITIAL "C", only the part before the first C is converted:
      *> xyCABC (S7).
      *> S8 "ABXCYABXC": the characters after the first X and before the
      *> first Y (one, C) are tallied and replaced: T 1, ABXQYABXC. S9
      *> "AAXBAAYAAB" with the optional word INITIAL left out: ALL A
      *> before X is 2, LEADING A after Y is 2, T 4; ALL A before X
      *> becomes Q and every character after Y becomes "-": QQXBAAY---.
      *> S10 "ABXCYDEF12": CHARACTERS BEFORE X is 2 and CHARACTERS AFTER Y
      *> is 5, T 7; ALL A before X becomes 1 and ALL E after Y becomes 5:
      *> 1BXCYD5F12.
      *> S11 "ABXCYDEF12" with two tallying counters and two replacing
      *> phrases: T counts the characters before X (2), U counts those
      *> after Y (5); the characters before X become "-" and those after
      *> Y become "+": --XCY+++++. S12 "AXABYAB" format 3: T counts every
      *> A (3), then two replacing phrases each with AFTER and BEFORE
      *> change only the characters between the first X and the first Y:
      *> A to 1 and B to 2, AX12YAB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030U1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC X(10).
       01  T PIC 99.
       01  TE PIC Z9.
       01  U PIC 99.
       01  UE PIC Z9.
       01  CA PIC X VALUE "A".
       01  CB PIC X VALUE "B".
       01  CC PIC X VALUE "C".
       01  CQ PIC X VALUE "Q".
       01  CX PIC X VALUE "X".
       01  CY PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "ABXCYDEF12" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR CHARACTERS BEFORE INITIAL "X"
               REPLACING CHARACTERS BY "-" AFTER INITIAL "Y".
           MOVE T TO TE
           DISPLAY "S1 " TE " " D.
           MOVE "AAXBAAYAAB" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR ALL "A"
                   AFTER INITIAL "X" BEFORE INITIAL "Y"
               REPLACING ALL "A" BY "-"
                   AFTER INITIAL "X" BEFORE INITIAL "Y".
           MOVE T TO TE
           DISPLAY "S2 " TE " " D.
           MOVE "AAABAAAB" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR LEADING CA ALL CB
               REPLACING LEADING CA BY CQ FIRST CB BY "+".
           MOVE T TO TE
           DISPLAY "S3 " TE " " D.
           MOVE "ABCABCABC" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR ALL CA BEFORE INITIAL CC
                   ALL CC AFTER INITIAL CB
               REPLACING ALL CC BY "9" AFTER INITIAL CB.
           MOVE T TO TE
           DISPLAY "S4 " TE " " D.
           MOVE "ABXDEF" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR ALL "A"
               REPLACING CHARACTERS BY CQ BEFORE INITIAL "X".
           MOVE T TO TE
           DISPLAY "S5 " TE " " D.
           MOVE "ABCABC" TO D.
           INSPECT D CONVERTING "ABC" TO "xyz".
           DISPLAY "S6 " D.
           MOVE "ABCABC" TO D.
           INSPECT D CONVERTING "ABC" TO "xyz" BEFORE INITIAL "C".
           DISPLAY "S7 " D.
           MOVE "ABXCYABXC" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR CHARACTERS AFTER INITIAL CX
                   BEFORE INITIAL CY
               REPLACING CHARACTERS BY CQ AFTER INITIAL CX
                   BEFORE INITIAL CY.
           MOVE T TO TE
           DISPLAY "S8 " TE " " D.
           MOVE "AAXBAAYAAB" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR ALL "A" BEFORE "X"
                   LEADING "A" AFTER "Y"
               REPLACING ALL CA BY CQ BEFORE "X"
                   CHARACTERS BY "-" AFTER "Y".
           MOVE T TO TE
           DISPLAY "S9 " TE " " D.
           MOVE "ABXCYDEF12" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR CHARACTERS BEFORE INITIAL CX
                   CHARACTERS AFTER INITIAL CY
               REPLACING ALL "A" BY "1" BEFORE INITIAL CX
                   ALL "E" BY "5" AFTER INITIAL CY.
           MOVE T TO TE
           DISPLAY "S10 " TE " " D.
           MOVE "ABXCYDEF12" TO D.
           MOVE 0 TO T.
           MOVE 0 TO U.
           INSPECT D TALLYING T FOR CHARACTERS BEFORE INITIAL CX
                   U FOR CHARACTERS AFTER INITIAL CY
               REPLACING CHARACTERS BY "-" BEFORE INITIAL CX
                   CHARACTERS BY "+" AFTER INITIAL CY.
           MOVE T TO TE
           MOVE U TO UE
           DISPLAY "S11 " TE " " UE " " D.
           MOVE "AXABYAB" TO D.
           MOVE 0 TO T.
           INSPECT D TALLYING T FOR ALL "A"
               REPLACING ALL "A" BY "1" AFTER INITIAL CX
                   BEFORE INITIAL CY
               ALL "B" BY "2" AFTER INITIAL CX BEFORE INITIAL CY.
           MOVE T TO TE
           DISPLAY "S12 " TE " " D.
           STOP RUN.
