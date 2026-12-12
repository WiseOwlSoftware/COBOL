      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_27_2
      *> rules: [1985-FMT-VI.6.27.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.27.2 (THE UNSTRING STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTR85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SRC   PIC X(8) VALUE "ABC  DEF".
       01  WS-A1    PIC X(5).
       01  WS-A2    PIC X(5).
       01  WS-D1    PIC X(1).
       01  WS-C1    PIC 9.
       01  WS-C2    PIC 9.
       01  WS-T     PIC 99 VALUE 0.
       01  WS-C1-E PIC X.
       01  WS-C2-E PIC X.
       01  WS-T-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING WS-SRC DELIMITED BY ALL SPACE
               INTO WS-A1 DELIMITER IN WS-D1 COUNT IN WS-C1
                    WS-A2 COUNT IN WS-C2
               TALLYING IN WS-T
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-UNSTRING
           MOVE WS-C1 TO WS-C1-E
           DISPLAY "[" WS-A1 "]" WS-C1-E
           MOVE WS-C2 TO WS-C2-E
           DISPLAY "[" WS-A2 "]" WS-C2-E
           MOVE WS-T TO WS-T-E
           DISPLAY WS-T-E
           EXIT PROGRAM.
       END PROGRAM UNSTR85.
      *>--- test
      *> id: 1985-GR-VI_6_27_4-10
      *> rules: [1985-GR-VI.6.27.4-10]
      *> accept: [85]
      *>---
      *> §1985:VI.6.27.4 GR10 (THE UNSTRING STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNS10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(10) VALUE "AB*#CD%@EF".
       01 DLM PIC X(2) VALUE "%@".
       01 D1 PIC XX.
       01 D2 PIC XX.
       01 D3 PIC XX.
       PROCEDURE DIVISION.
       P1.
           UNSTRING SRC DELIMITED BY "*#" OR DLM
               INTO D1 D2 D3.
           DISPLAY D1.
           DISPLAY D2.
           DISPLAY D3.
           EXIT PROGRAM.
       END PROGRAM UNS10.
      *>--- test
      *> id: g85_f08_08
      *> rules: [1985-GR-VI.6.27.4-10]
      *> accept: [85]
      *>---
      *> §1985:VI.6.27.4 GR10 - "Literal-1 or the content of the data
      *> item referenced by identifier-2 can contain any character in
      *> the computer's character set."  The delimiters here are an item
      *> holding LOW-VALUE (a character of the set, not printable), the
      *> literal x"y (lower case letters and an embedded quotation
      *> mark), and the literal "; " (semicolon and space).
      *> Expected (derived): SRC = "AB" LOW-VALUE "CD" 'x"y' "EF" "; "
      *> "GH" padded with spaces to 20.  §1985:VI.6.27.4 GR12 and GR13
      *> split it at each delimiter: D1 "AB" (delimiter LOW-VALUE), D2
      *> "CD" (delimiter 'x"y' into DL2), D3 "EF" (COUNT 2), D4 = the
      *> rest "GH" + spaces, truncated to 4 = "GH  ".  §1985:VI.6.27.4
      *> GR16: TALLYING counts 4 fields from 0.
      *> A leg fails if a delimiter holding LOW-VALUE, a quotation mark,
      *> a lower case letter, ';' or a space is not matched as written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0808.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC                PIC X(20).
       01  DLM                PIC X VALUE LOW-VALUE.
       01  D1                 PIC X(4).
       01  D2                 PIC X(4).
       01  D3                 PIC X(4).
       01  D4                 PIC X(4).
       01  DL1                PIC X.
       01  DL2                PIC X(3).
       01  C3                 PIC 99 VALUE 0.
       01  TL                 PIC 99 VALUE 0.
       01  C3-E PIC Z9.
       01  TL-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE "AB?CDx""yEF; GH" TO SRC.
           MOVE LOW-VALUE TO SRC (3:1).
           UNSTRING SRC DELIMITED BY DLM OR "x""y" OR "; "
               INTO D1 DELIMITER IN DL1
                    D2 DELIMITER IN DL2
                    D3 COUNT IN C3
                    D4
               TALLYING IN TL.
           DISPLAY "D1=[" D1 "] D2=[" D2 "] D3=[" D3 "] D4=[" D4 "]".
           IF DL1 = LOW-VALUE
               DISPLAY "DL1=LOW-VALUE"
           ELSE
               DISPLAY "DL1 WRONG".
           MOVE C3 TO C3-E
           MOVE TL TO TL-E
           DISPLAY "DL2=[" DL2 "] C3=" C3-E " TL=" TL-E.
           EXIT PROGRAM.
       END PROGRAM G85F0808.
      *>--- test
      *> id: g85_f14_05
      *> rules: [1985-GR-VI.6.27.4-17]
      *> accept: [85]
      *>---
      *> §1985:VI.6.27.4 GR17 - an overflow condition arises when (a)
      *> the POINTER value at initiation is less than 1 or greater than
      *> the size of identifier-1, or (b) all receiving areas have been
      *> acted upon while identifier-1 holds unexamined characters.
      *> §1985:VI.6.27.4 GR18: the operation is terminated and ON
      *> OVERFLOW runs; §1985:VI.6.27.4 GR20: otherwise NOT ON OVERFLOW
      *> runs. A1 P=0 and A2 P=7 (SRC is 6) overflow at initiation: R1
      *> keeps *** and P is unchanged, nothing examined
      *> (§1985:VI.6.27.4 GR15). A3 P=6 (equal to the size) is not
      *> overflow: F is examined, P ends 07. A4 P=1 examines all six
      *> (R1 truncates to ABC): truncation is no overflow. B1 AB,CD,EF
      *> into two receivers leaves EF unexamined: overflow. B2 AB,CD
      *> exhausts the sender: no overflow. B3 without DELIMITED BY
      *> takes three characters per receiver, so G is unexamined:
      *> overflow. Each leg fails on the wrong branch or a transfer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1405.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC6  PIC X(6) VALUE "ABCDEF".
       01  SRC8  PIC X(8) VALUE "AB,CD,EF".
       01  SRC5  PIC X(5) VALUE "AB,CD".
       01  SRC7  PIC X(7) VALUE "ABCDEFG".
       01  R1    PIC X(3).
       01  R2    PIC X(3).
       01  P     PIC 99.
       01  P-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "*" TO R1.
           MOVE 0 TO P.
           UNSTRING SRC6 DELIMITED BY "," INTO R1 WITH POINTER P
               ON OVERFLOW DISPLAY "A1 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A1 NO OVERFLOW"
           END-UNSTRING.
           MOVE P TO P-E
           DISPLAY "A1 [" R1 "] " P-E.
           MOVE ALL "*" TO R1.
           MOVE 7 TO P.
           UNSTRING SRC6 DELIMITED BY "," INTO R1 WITH POINTER P
               ON OVERFLOW DISPLAY "A2 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A2 NO OVERFLOW"
           END-UNSTRING.
           MOVE P TO P-E
           DISPLAY "A2 [" R1 "] " P-E.
           MOVE ALL "*" TO R1.
           MOVE 6 TO P.
           UNSTRING SRC6 DELIMITED BY "," INTO R1 WITH POINTER P
               ON OVERFLOW DISPLAY "A3 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A3 NO OVERFLOW"
           END-UNSTRING.
           MOVE P TO P-E
           DISPLAY "A3 [" R1 "] " P-E.
           MOVE ALL "*" TO R1.
           MOVE 1 TO P.
           UNSTRING SRC6 DELIMITED BY "," INTO R1 WITH POINTER P
               ON OVERFLOW DISPLAY "A4 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A4 NO OVERFLOW"
           END-UNSTRING.
           MOVE P TO P-E
           DISPLAY "A4 [" R1 "] " P-E.
           UNSTRING SRC8 DELIMITED BY "," INTO R1 R2
               ON OVERFLOW DISPLAY "B1 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B1 NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "B1 [" R1 "][" R2 "]".
           UNSTRING SRC5 DELIMITED BY "," INTO R1 R2
               ON OVERFLOW DISPLAY "B2 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B2 NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "B2 [" R1 "][" R2 "]".
           UNSTRING SRC7 INTO R1 R2
               ON OVERFLOW DISPLAY "B3 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B3 NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "B3 [" R1 "][" R2 "]".
           EXIT PROGRAM.
       END PROGRAM G85F1405.
      *>--- test
      *> id: pb5816_unstring_zero_length_sender_overflow
      *> rules: [1985-GR-VI.6.27.4-17]
      *> accept: [85]
      *>---
      *> kb/Work PB5816, PB5858 - OG is OCCURS 0 TO 8 DEPENDING ON WC (§1985:VI.5.8.3 SR5: integer-1 may be zero) with WC = 0, so as a
      *> sender its size is 0 (§1985:VI.5.8.4 GR3a). §1985:VI.6.27.4 GR17a: "An UNSTRING is initiated, and the value in the
      *> data item referenced by identifier-7 is less than 1 or greater than the size of the data item referenced by
      *> identifier-1" is an overflow condition, and GR18 terminates the operation with ON OVERFLOW run. COBOL-85 has no
      *> zero-length-item rule, so leg A (POINTER 1 > size 0) is an overflow, WX and the pointer untouched. Leg B (WC = 1,
      *> pointer 2 > size 1) is an overflow too: the control that always held.
      *> Legs C, D and E have NO POINTER phrase, so there is no identifier-7 for GR17a to test and GR13a examines "beginning
      *> with the leftmost character position". GR17b needs "characters that have not been examined", and a sender of size 0 has
      *> none, so by GR20 NOT ON OVERFLOW runs. GR13: "When the UNSTRING statement is initiated, the current receiving area is
      *> the data item referenced by identifier-4. Data is transferred": the first transfer happens, examining zero characters
      *> (13b: the end of the sender ends the examination), which are an alphanumeric data item MOVEd into the receiving area
      *> (13c), so WX is space filled. A DELIMITER IN item is space filled when the delimiting condition is the end of the
      *> sender (13d), a COUNT IN item receives the number of characters examined, 0 (13e), and the TALLYING item grows by 1
      *> for the one receiving item accessed (GR7, GR16): 5 + 1 = 06. The second receiving item (WY) is never reached (13g).
      *> Leg E: §1985:VI.6.19.4 GR4b, "When a numeric or numeric edited item is the receiving item, alignment by decimal point and any
      *> necessary zero filling takes place as previously defined": the zero characters examined supply no digit, so every digit
      *> position of the receiving item PIC 9(3) is zero filled and WN is 000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5816A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC X(3) VALUE "QQQ".
       01 WY PIC X(3) VALUE "RRR".
       01 WN PIC 9(3) VALUE 123.
       01 WD PIC X(2) VALUE "ZZ".
       01 WK PIC 99 VALUE 55.
       01 WT PIC 99 VALUE 5.
       01 WP PIC 99 VALUE 1.
       01 WC PIC 9 VALUE 0.
       01 OG.
          05 OE PIC X OCCURS 0 TO 8 DEPENDING ON WC.
       01  WP-E PIC Z9.
       01  WK-E PIC Z9.
       01  WT-E PIC Z9.
       01  WN-E PIC ZZ9.
       PROCEDURE DIVISION.
       P0.
           UNSTRING OG INTO WX WITH POINTER WP
               ON OVERFLOW DISPLAY "A OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A NO OVERFLOW"
           END-UNSTRING.
           MOVE WP TO WP-E
           DISPLAY "A X=[" WX "] P=" WP-E.
           UNSTRING OG INTO WX
               ON OVERFLOW DISPLAY "C OVERFLOW"
               NOT ON OVERFLOW DISPLAY "C NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "C X=[" WX "]".
           MOVE "QQQ" TO WX.
           UNSTRING OG DELIMITED BY "," INTO WX DELIMITER IN WD
               COUNT IN WK WY TALLYING IN WT
               ON OVERFLOW DISPLAY "D OVERFLOW"
               NOT ON OVERFLOW DISPLAY "D NO OVERFLOW"
           END-UNSTRING.
           MOVE WK TO WK-E
           MOVE WT TO WT-E
           DISPLAY "D X=[" WX "] Y=[" WY "] D=[" WD "] K=" WK-E
               " T=" WT-E.
           UNSTRING OG INTO WN
               ON OVERFLOW DISPLAY "E OVERFLOW"
               NOT ON OVERFLOW DISPLAY "E NO OVERFLOW"
           END-UNSTRING.
           MOVE WN TO WN-E
           DISPLAY "E N=" WN-E.
           MOVE "QQQ" TO WX.
           MOVE 1 TO WC. MOVE "Z" TO OE (1). MOVE 2 TO WP.
           UNSTRING OG INTO WX WITH POINTER WP
               ON OVERFLOW DISPLAY "B OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B NO OVERFLOW"
           END-UNSTRING.
           MOVE WP TO WP-E
           DISPLAY "B X=[" WX "] P=" WP-E.
           EXIT PROGRAM.
       END PROGRAM PB5816A.
      *>--- test
      *> id: 1985-GR-VI_6_27_4-18
      *> rules: [1985-GR-VI.6.27.4-18]
      *> accept: [85]
      *>---
      *> §1985:VI.6.27.4 GR18 (THE UNSTRING STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(7) VALUE "AB,CD,E".
       01  F1  PIC X(2).
       01  F2  PIC X(2).
       PROCEDURE DIVISION.
       P1.
           UNSTRING SRC DELIMITED BY "," INTO F1 F2
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-UNSTRING
           DISPLAY "F1=" F1 " F2=" F2
           DISPLAY "END"
           EXIT PROGRAM.
       END PROGRAM UNSOVF.
      *>--- test
      *> id: g85_bf02_05
      *> rules: [1985-GR-VI.6.27.4-8]
      *> accept: [85]
      *>---
      *> §1985:VI.6.27.4 GR8 - a figurative constant delimiter stands for
      *> ONE character: SPACE (A) and ZERO (D) split at every single
      *> occurrence, so two contiguous ones leave an empty (space-filled)
      *> field; with ALL, contiguous occurrences of literal-1 (figurative
      *> or not) count as one (B, C, E) and one occurrence is moved to the
      *> DELIMITER IN item (C: '*', E: '0', each space filled by the MOVE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0205.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-S1   PIC X(9) VALUE "AB  CD EF".
       01  WS-S2   PIC X(7) VALUE "AB***CD".
       01  WS-S3   PIC X(5) VALUE "10020".
       01  WS-R1   PIC X(3).
       01  WS-R2   PIC X(3).
       01  WS-R3   PIC X(3).
       01  WS-D1   PIC X(3).
       01  WS-D2   PIC X(3).
       01  WS-C1   PIC 9.
       01  WS-T    PIC 99.
       01  WS-T-E PIC Z9.
       01  WS-C1-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM CLEAR-PARA.
           UNSTRING WS-S1 DELIMITED BY SPACE
               INTO WS-R1 WS-R2 WS-R3 TALLYING IN WS-T.
           MOVE WS-T TO WS-T-E
           DISPLAY "A [" WS-R1 "][" WS-R2 "][" WS-R3 "] " WS-T-E.
           PERFORM CLEAR-PARA.
           UNSTRING WS-S1 DELIMITED BY ALL SPACE
               INTO WS-R1 WS-R2 WS-R3 TALLYING IN WS-T.
           MOVE WS-T TO WS-T-E
           DISPLAY "B [" WS-R1 "][" WS-R2 "][" WS-R3 "] " WS-T-E.
           PERFORM CLEAR-PARA.
           UNSTRING WS-S2 DELIMITED BY ALL "*"
               INTO WS-R1 DELIMITER IN WS-D1 COUNT IN WS-C1
                    WS-R2.
           MOVE WS-C1 TO WS-C1-E
           DISPLAY "C [" WS-R1 "][" WS-D1 "]" WS-C1-E "[" WS-R2 "]".
           PERFORM CLEAR-PARA.
           UNSTRING WS-S3 DELIMITED BY ZERO
               INTO WS-R1 WS-R2 WS-R3.
           DISPLAY "D [" WS-R1 "][" WS-R2 "][" WS-R3 "]".
           PERFORM CLEAR-PARA.
           UNSTRING WS-S3 DELIMITED BY ALL ZERO
               INTO WS-R1 DELIMITER IN WS-D1
                    WS-R2 DELIMITER IN WS-D2.
           DISPLAY "E [" WS-R1 "][" WS-D1 "][" WS-R2 "][" WS-D2 "]".
           EXIT PROGRAM.
       CLEAR-PARA.
           MOVE "***" TO WS-R1 WS-R2 WS-R3.
           MOVE "###" TO WS-D1 WS-D2.
           MOVE 0 TO WS-C1 WS-T.
       END PROGRAM G85BF0205.
      *>--- test
      *> id: 1985-SR-VI_6_27_3-2
      *> rules: [1985-SR-VI.6.27.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.27.3 SR2 (THE UNSTRING STATEMENT). A refusal: the
      *> rule forbids line 11 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1651 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. UNS1.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  WS-NUM PIC 9(4) VALUE 1234.
000700 01  WS-ALP PIC X(4) VALUE "1234".
000800 01  WS-OUT PIC X(4).
000900 PROCEDURE DIVISION.
001000 P1.
001100     UNSTRING WS-NUM DELIMITED BY "," INTO WS-OUT.
001200     DISPLAY WS-OUT.
001300     STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_27_3-3
      *> rules: [1985-SR-VI.6.27.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.27.3 SR3 (THE UNSTRING STATEMENT). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL1626 there; a compiler that accepts it
      *> fails. Placed from written and run by the triage of the drafts
      *> that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(9) VALUE "1234,ABCD".
       01  OUT-1 PIC 9(4) USAGE IS COMPUTATIONAL.
       01  OUT-2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY "," INTO OUT-1 OUT-2.
           DISPLAY OUT-2.
           STOP RUN.
      *>--- test
      *> id: g85_f14_04
      *> rules: [1985-SR-VI.6.27.3-6, 1985-GR-VI.6.27.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.27.3 SR6 - DELIMITER IN and COUNT IN 'may be
      *> specified only if the DELIMITED BY phrase is specified': both
      *> statements below take that permitted form and must translate
      *> and run (a refusal of either fails the case).
      *> §1985:VI.6.27.4 GR5 - the COUNT item holds the number of
      *> characters of identifier-1 isolated for the move to
      *> identifier-4, and 'does not include a count of the delimiter
      *> character(s)' (§1985:VI.6.27.4 GR13e: the number examined,
      *> excluding the delimiter). U1 on AB,CDE--FGHI: R1 receives A
      *> (MOVE truncation) but counts 02, the characters isolated, not
      *> moved; R2 CDE counts 03 although its delimiter -- is two
      *> characters; R3 FGHI ends at the end of SRC, counts 04, and its
      *> DELIMITER IN item is space filled (§1985:VI.6.27.4 GR13d). U2
      *> on XY,,Z: the empty field between two delimiters counts 00
      *> and R2 is space filled (§1985:VI.6.27.4 GR9). A count that
      *> includes the delimiter (03, 05, ...) or counts the moved
      *> characters (01 for R1) fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1404.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC   PIC X(12) VALUE "AB,CDE--FGHI".
       01  SRC2  PIC X(5)  VALUE "XY,,Z".
       01  R1    PIC X.
       01  R2    PIC X(5).
       01  R3    PIC X(6).
       01  D1    PIC XX.
       01  D2    PIC XX.
       01  D3    PIC XX.
       01  C1    PIC 99.
       01  C2    PIC 99.
       01  C3    PIC 99.
       01  C1-E PIC Z9.
       01  C2-E PIC Z9.
       01  C3-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "*" TO D3.
           UNSTRING SRC DELIMITED BY "," OR "--"
               INTO R1 DELIMITER IN D1 COUNT IN C1
                    R2 DELIMITER IN D2 COUNT IN C2
                    R3 DELIMITER IN D3 COUNT IN C3
           END-UNSTRING.
           MOVE C1 TO C1-E
           DISPLAY "U1 [" R1 "] " C1-E " [" D1 "]".
           MOVE C2 TO C2-E
           DISPLAY "U1 [" R2 "] " C2-E " [" D2 "]".
           MOVE C3 TO C3-E
           DISPLAY "U1 [" R3 "] " C3-E " [" D3 "]".
           MOVE ALL "*" TO R2.
           UNSTRING SRC2 DELIMITED BY ","
               INTO R1 COUNT IN C1
                    R2 COUNT IN C2
                    R3 COUNT IN C3
           END-UNSTRING.
           MOVE C1 TO C1-E
           DISPLAY "U2 [" R1 "] " C1-E.
           MOVE C2 TO C2-E
           DISPLAY "U2 [" R2 "] " C2-E.
           MOVE C3 TO C3-E
           DISPLAY "U2 [" R3 "] " C3-E.
           EXIT PROGRAM.
       END PROGRAM G85F1404.
      *>--- test
      *> id: 1985-SR-VI_6_27_3-7
      *> rules: [1985-SR-VI.6.27.3-7]
      *> portable: unverified
      *>---
      *> §1985:VI.6.27.3 SR7 (THE UNSTRING STATEMENT). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0900 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(7) VALUE "AB,CD".
       01 T1 PIC X(5).
       01 T2 PIC X(5).
       PROCEDURE DIVISION.
       P1.
           UNSTRING SRC (1:5) DELIMITED BY ","
               INTO T1 T2.
           DISPLAY T1.
           DISPLAY T2.
           STOP RUN.
