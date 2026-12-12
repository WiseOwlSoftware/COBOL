      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f13_03
      *> rules: [1985-GR-VI.6.18.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR9 - in Format 1 (TALLYING) identifier-1 is a
      *> sending data item. Two consequences are observable:
      *> (a) TALLYING never changes identifier-1 (T1, T4 with the
      *>     unchanged-content lines);
      *> (b) identifier-1 may be a function-identifier: §1985:IV.4.3.8.3.3
      *>     SR3 admits an alphanumeric function-identifier anywhere an
      *>     identifier is permitted except as a receiving operand, and
      *>     GR9 makes identifier-1 of Format 1 a sending one (T2, T3;
      *>     §1985:VI.6.18.4 GR5 names the function-identifier case).
      *> Why each leg can fail: a refusal of T2 or T3 at 85 rejects
      *> legal source; a count other than the derived one, or a changed
      *> W1, W2 or S1, contradicts the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1303.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1  PIC X(8) VALUE "ABRACADA".
       01  W2  PIC X(6) VALUE "banana".
       01  S1  PIC S9(4) VALUE -1201.
       01  CNT PIC 9(4).
       01  CNT-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 0 TO CNT.
           INSPECT W1 TALLYING CNT FOR ALL "A".
           MOVE CNT TO CNT-E
           DISPLAY "T1=" CNT-E " W1=" W1.
           MOVE 0 TO CNT.
           INSPECT FUNCTION UPPER-CASE (W2) TALLYING CNT FOR ALL "A".
           MOVE CNT TO CNT-E
           DISPLAY "T2=" CNT-E " W2=" W2.
           MOVE 0 TO CNT.
           INSPECT FUNCTION REVERSE (W1) TALLYING CNT FOR LEADING "A".
           MOVE CNT TO CNT-E
           DISPLAY "T3=" CNT-E " W1=" W1.
           MOVE 0 TO CNT.
           INSPECT S1 TALLYING CNT FOR ALL "1".
           MOVE CNT TO CNT-E
           DISPLAY "T4=" CNT-E.
           IF S1 = -1201
               DISPLAY "S1=UNCHANGED"
           ELSE
               DISPLAY "S1=CHANGED".
           EXIT PROGRAM.
       END PROGRAM G85F1303.
      *>--- test
      *> id: 1985-GR-VI_6_18_5-T4_1
      *> rules: [1985-GR-VI.6.18.5-T4.1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.5 Example 4, its result row (Table 4 row 1): ITEM
      *> "ABABABABC", TALLYING COUNT-0 FOR ALL "AB" AFTER "BA" BEFORE "BC"
      *> gives COUNT-0 1, and REPLACING ALL "AB" BY "XY" AFTER "BA" BEFORE
      *> "BC" gives "ABABXYABC" (COUNT-0 zero before the statement, as
      *> the clause's p1 assumes). The AB at positions 7-8 runs into the
      *> BEFORE "BC" at 8-9; only the printed row fixes that it is not
      *> counted (kb/Work PB6001, refuter 85e-01). The program checks
      *> itself: OK lines only when the printed results come back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EX4T41.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM     PIC X(9).
       01  COUNT-0  PIC 99 VALUE 0.
       01  COUNT-0-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABABABABC" TO ITEM.
           INSPECT ITEM TALLYING
                COUNT-0 FOR ALL "AB" AFTER "BA" BEFORE "BC".
           INSPECT ITEM REPLACING
                ALL "AB" BY "XY" AFTER "BA" BEFORE "BC".
           MOVE COUNT-0 TO COUNT-0-E
           DISPLAY "COUNT-0 " COUNT-0-E " ITEM " ITEM.
           IF COUNT-0 = 1
               DISPLAY "COUNT OK"
           ELSE
               DISPLAY "COUNT WRONG".
           IF ITEM = "ABABXYABC"
               DISPLAY "FINAL OK"
           ELSE
               DISPLAY "FINAL WRONG".
           EXIT PROGRAM.
       END PROGRAM EX4T41.
      *>--- test
      *> id: 1985-GR-VI_6_18_5-p7
      *> rules: [1985-GR-VI.6.18.5-p7]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.5 p7, Example 5: "The above INSPECT is equivalent
      *> to the following INSPECT": INSPECT ITEM CONVERTING "ABCD" TO
      *> "XYZX" AFTER QUOTE BEFORE "#" acts as the REPLACING of the four
      *> ALL phrases shown, and the printed row gives both, from
      *> AC"AEBDFBCD#AB"D, the value AC"XEYXFYZX#AB"D. The program runs
      *> both statements on equal copies and checks each result and that
      *> they agree (kb/Work PB6001, refuter 85e-01).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EX5P7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-C   PIC X(16).
       01  ITEM-R   PIC X(16).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AC""AEBDFBCD#AB""D" TO ITEM-C.
           MOVE ITEM-C TO ITEM-R.
           INSPECT ITEM-C CONVERTING
                "ABCD" TO "XYZX" AFTER QUOTE BEFORE "#".
           INSPECT ITEM-R REPLACING
                ALL "A" BY "X" AFTER QUOTE BEFORE "#"
                ALL "B" BY "Y" AFTER QUOTE BEFORE "#"
                ALL "C" BY "Z" AFTER QUOTE BEFORE "#"
                ALL "D" BY "X" AFTER QUOTE BEFORE "#".
           DISPLAY "CONVERTING " ITEM-C.
           DISPLAY "REPLACING  " ITEM-R.
           IF ITEM-C = "AC""XEYXFYZX#AB""D"
               DISPLAY "CONVERTING OK"
           ELSE
               DISPLAY "CONVERTING WRONG".
           IF ITEM-C = ITEM-R
               DISPLAY "EQUIVALENT OK"
           ELSE
               DISPLAY "EQUIVALENT WRONG".
           EXIT PROGRAM.
       END PROGRAM EX5P7.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-1
      *> rules: [1985-SR-VI.6.18.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.3 SR1: "Identifier-1 must reference either a
      *> group item or any category of elementary item described,
      *> implicitly or explicitly, as USAGE IS DISPLAY." The legal
      *> form: INSPECT names a group item, an alphabetic item and a
      *> numeric item, each of USAGE DISPLAY, and each statement takes
      *> its effect (§1985:VI.6.18.4 GR1 onward counts and replaces
      *> by the characters of the item). Each leg fails if the
      *> compiler refuses its operand: GRP tallies two A in "ABAB",
      *> ALPHA ends "CBC", NUM holds two 1 in "121".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3178SR6181.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  G1      PIC X(2) VALUE "AB".
           05  G2      PIC X(2) VALUE "AB".
       01  ALPHA       PIC A(3) VALUE "ABA".
       01  NUM         PIC 9(3) VALUE 121.
       01  CNT1        PIC 99 VALUE 0.
       01  CNT2        PIC 99 VALUE 0.
       01  CNT1-E      PIC Z9.
       01  CNT2-E      PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT GRP TALLYING CNT1 FOR ALL "A".
           MOVE CNT1 TO CNT1-E.
           DISPLAY "GROUP " CNT1-E.
           INSPECT ALPHA REPLACING ALL "A" BY "C".
           DISPLAY ALPHA.
           INSPECT NUM TALLYING CNT2 FOR ALL "1".
           MOVE CNT2 TO CNT2-E.
           DISPLAY "NUMERIC " CNT2-E.
           EXIT PROGRAM.
       END PROGRAM PB3178SR6181.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-10
      *> rules: [1985-SR-VI.6.18.3-10]
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR10 (THE INSPECT STATEMENT). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6859 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPDUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "ABCA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X CONVERTING "ABA" TO "XYZ".
           DISPLAY WS-X.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-2
      *> rules: [1985-SR-VI.6.18.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR2 (THE INSPECT STATEMENT). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0847 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(4) VALUE "ABCA".
       01 W-T PIC 99 VALUE 0.
       01 W-X PIC X VALUE "A".
       01 W-N PIC 9 COMP VALUE 1.
       PROCEDURE DIVISION.
       P1.
           INSPECT W-S TALLYING W-T FOR ALL W-N.
           DISPLAY W-T.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-2-refmod-group
      *> rules: [1985-SR-VI.6.18.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5216. §1985:VI.6.18.3 SR2: "Identifier-3, ... ,
      *> identifier-n must reference an elementary item described,
      *> implicitly or explicitly, as USAGE IS DISPLAY." A reference-
      *> modified identifier references a unique data item that "is
      *> considered an elementary data item without the JUSTIFIED
      *> clause" (§1985:IV.4.3.8.4.4 GR5), and a group whose usage is
      *> DISPLAY may be reference modified (§1985:IV.4.3.8.4.3 SR1), so
      *> G (1:2) is the elementary item "AB" and G (1:1), G (2:1) are
      *> the elementary items "A" and "B": each is a legal identifier-3,
      *> identifier-5, identifier-6 and identifier-7. Each of the three
      *> statements fails if the compiler refuses the group's slice.
      *> Expected, from the rules: the string ABABCABAAB holds AB four
      *> times (positions 1, 3, 6 and 9); REPLACING ALL "AB" BY "AB"
      *> leaves it unchanged; CONVERTING "A" TO "B" turns every A into
      *> B, giving BBBBCBBBBB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSRMG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 G1 PIC X VALUE "A".
           05 G2 PIC X VALUE "B".
       01  X PIC X(10) VALUE "ABABCABAAB".
       01  N PIC 99 VALUE 0.
       01  NX PIC XX.
       PROCEDURE DIVISION.
       P1.
           INSPECT X TALLYING N FOR ALL G (1:2).
           MOVE N TO NX.
           DISPLAY "N " NX.
           INSPECT X REPLACING ALL "AB" BY G (1:2).
           INSPECT X CONVERTING G (1:1) TO G (2:1).
           DISPLAY "X " X.
           EXIT PROGRAM.
       END PROGRAM INSRMG.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-3
      *> rules: [1985-SR-VI.6.18.3-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.3 SR3 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP85.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC X(6) VALUE "A B C ".
       01  WS-N    PIC 99   VALUE 0.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X TALLYING WS-N FOR ALL SPACE.
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           EXIT PROGRAM.
       END PROGRAM INSP85.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-4-at-85
      *> rules: [1985-SR-VI.6.18.3-4]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.3 SR4: "No more than one BEFORE phrase and one
      *> AFTER phrase can be specified for any one ALL, LEADING,
      *> CHARACTERS, FIRST, or CONVERTING phrase." The legal form is
      *> the most the rule allows: one AFTER and one BEFORE phrase on
      *> one ALL phrase. The region is the text after the first "X"
      *> and before the first "Z" of "AAXAAZAA", positions 4 and 5,
      *> so the tally is 2; the leg fails if the compiler refuses the
      *> two phrases or counts the "A" outside the region.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3178SR6184.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S           PIC X(8) VALUE "AAXAAZAA".
       01  CNT         PIC 99 VALUE 0.
       01  CNT-E       PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT S TALLYING CNT FOR ALL "A"
               AFTER INITIAL "X" BEFORE INITIAL "Z".
           MOVE CNT TO CNT-E.
           DISPLAY "TALLY " CNT-E.
           EXIT PROGRAM.
       END PROGRAM PB3178SR6184.
      *>--- test
      *> id: 1985-SR-VI_6_18_3-5
      *> rules: [1985-SR-VI.6.18.3-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.3 SR5 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-STR PIC X(8) VALUE "ABABCAAB".
       01  WS-CNT PIC 9(2) VALUE ZERO.
       01  WS-ID3 PIC XX VALUE "AB".
       01  WS-ID4 PIC XX VALUE "CA".
       01  WS-ID5 PIC XX VALUE "XY".
       01  WS-CNT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-STR TALLYING WS-CNT
               FOR ALL "AB" BEFORE INITIAL "CA".
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E.
           INSPECT WS-STR REPLACING ALL WS-ID3 BY WS-ID5
               AFTER INITIAL WS-ID4.
           DISPLAY WS-STR.
           INSPECT WS-STR REPLACING FIRST "BA" BY "ZZ".
           DISPLAY WS-STR.
           EXIT PROGRAM.
       END PROGRAM INSP5.
      *>--- test
      *> id: pb5859-inspect-tallying-refmod-counter
      *> rules: [1985-SR-VI.6.18.3-6]
      *> portable: unverified
      *>---
      *> §1985:VI.6.18.3 SR6 (cite.py --check: OK): "Identifier-2 must
      *> reference an elementary numeric data item". A reference
      *> modification of a numeric item creates a data item of class
      *> and category alphanumeric (§1985:IV.4.3.8.4.4 GR5, cite.py
      *> --check: OK), so N1 (1:2) is no elementary numeric data item
      *> and the counter is refused with COBOL0847 (kb/Work PB5859); it
      *> passed the binder and failed in the generated C# (CS1503). The
      *> control names N1 whole: the counter starts at 1234 and ALL "A"
      *> matches 5 times in AAXAAYA (positions 1, 2, 4, 5 and 7), so
      *> DISPLAY N1 prints 1239.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5859A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(7) VALUE "AAXAAYA".
       01 N1 PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       P1.
           INSPECT X TALLYING N1 (1:2) FOR ALL "A".
           DISPLAY N1.
           STOP RUN.
      *>--- test
      *> id: pb5859-inspect-tallying-whole-counter
      *> rules: [1985-SR-VI.6.18.3-6]
      *> accept: [85]
      *>---
      *> The control of pb5859-inspect-tallying-refmod-counter: the
      *> whole numeric item N1 is an elementary numeric data item. N1
      *> starts at 1234 and ALL "A" matches 5 times in AAXAAYA
      *> (positions 1, 2, 4, 5 and 7), so DISPLAY N1 prints 1239.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5859C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(7) VALUE "AAXAAYA".
       01 N1 PIC 9(4) VALUE 1234.
       01  N1-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           INSPECT X TALLYING N1 FOR ALL "A".
           MOVE N1 TO N1-E
           DISPLAY N1-E.
           EXIT PROGRAM.
       END PROGRAM PB5859C.
