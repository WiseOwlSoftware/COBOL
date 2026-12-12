      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2mov20_national_edited_sender_multi_receiver
      *> rules: [2002-GR-14.8.24.3-1, GR-14.9.25.4-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5678. §2002:14.8.24.3 GR1 - "Literal-1 or the
      *>   content of the data item referenced by identifier-1 is
      *>   moved to the data item referenced by each identifier-2 in
      *>   the order specified." (cite.py: OK). The content of a
      *>   national-edited sender is the national characters it holds,
      *>   the inserted B blank included, and of an alphanumeric-edited
      *>   one the same. With two receivers the intermediate result
      *>   item holds the sender; one that edits it again stores
      *>   "C" for "C D" and "A" for "A B".
      *>   SNE PIC NBN holds N"C D"; SXE PIC XBX holds "A B".
      *>   1 SNE to RN RN2 (national, five positions): [C D  ] twice.
      *>   2 SXE to RX RX2: [A B  ] twice.
      *>   3 SNE to RN and to the national-edited RNE (PIC NBN),
      *>     whose own editing (an insertion B between its two
      *>     positions) is the one editing applied, once: the
      *>     receiver takes the first two characters of the content,
      *>     "C" and " ", with the B inserted between them: [C  ].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SNE  PIC NBN  VALUE N"C D".
       01 SXE  PIC XBX  VALUE "A B".
       01 RN   PIC N(5).
       01 RN2  PIC N(5).
       01 RX   PIC X(5).
       01 RX2  PIC X(5).
       01 RNE  PIC NBN.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SNE TO RN RN2
           DISPLAY "1 [" RN "][" RN2 "]"
           MOVE SXE TO RX RX2
           DISPLAY "2 [" RX "][" RX2 "]"
           MOVE SNE TO RN RNE
           DISPLAY "3 [" RN "][" RNE "]"
           GOBACK.
       END PROGRAM G2MOV20.
      *>--- test
      *> id: g2mov18_cd_de_editing
      *> rules: [2002-GR-14.8.24.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.24.3 GR3 - "De-editing takes place only when the
      *>   sending operand is a numeric-edited data item and the
      *>   receiving item is a numeric or a numeric-edited data item."
      *>   The operands are communication-section items: CE1, CE2, CS
      *>   (numeric-edited), CN (numeric) and CX (alphanumeric) of the
      *>   record that implicitly redefines the input CD area
      *>   (§2002:A.1.2.2 SR5, 87 positions), and the CD's TEXT LENGTH
      *>   TL (an unsigned 9(4) at positions 75-78, §2002:A.1.2.3
      *>   GR2 h). The items used occupy positions 13-41, apart from SQ
      *>   (1-12) and TL. The facility draws COBOL0903.
      *> D1 CE1 "   123" (ZZ,ZZ9) to WS 9(5): de-edited 123 -> 00123.
      *> D2 CE1 " 1,234" to CE2 (Z,ZZ9), CD edited to CD edited:
      *>    de-edited 1234, re-edited -> "1,234".
      *> D3 CE1 to CN 9(5), CD edited to CD numeric -> 01234.
      *> D4 WS WE " 567" (ZZZ9) to TL -> 0567.
      *> D5 CE1 to CX X(6): the receiver is not numeric, so no
      *>    de-editing: the characters " 1,234" are moved.
      *> D6 CS "-012.50" (-999.99) to WS S9(3)V99 SIGN LEADING
      *>    SEPARATE: the de-edited value is signed (GR4 b)) -> image
      *>    "-01250" (shown through an alphanumeric REDEFINES).
      *> D7 CS to WS X(7): no de-editing -> "-012.50".
      *> Fails if a CD edited sender is not de-edited into a numeric
      *> receiver (D1-D4, D6) or is de-edited into an alphanumeric one
      *> (D5, D7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W5   PIC 9(5).
       01 WE   PIC ZZZ9.
       01 WS5  PIC S9(3)V99 SIGN LEADING SEPARATE.
       01 WS5X REDEFINES WS5 PIC X(6).
       01 WX7  PIC X(7).
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 CE1    PIC ZZ,ZZ9.
          05 CE2    PIC Z,ZZ9.
          05 CN     PIC 9(5).
          05 CX     PIC X(6).
          05 CS     PIC -999.99.
          05 FILLER PIC X(46).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 123 TO CE1.
           MOVE CE1 TO W5.
           DISPLAY "D1 CE1=[" CE1 "] W5=" W5.
           MOVE 1234 TO CE1.
           MOVE CE1 TO CE2.
           DISPLAY "D2 CE2=[" CE2 "]".
           MOVE CE1 TO CN.
           DISPLAY "D3 CN=" CN.
           MOVE 567 TO WE.
           MOVE WE TO TL.
           DISPLAY "D4 TL=" TL.
           MOVE CE1 TO CX.
           DISPLAY "D5 CX=[" CX "]".
           MOVE -12.5 TO CS.
           MOVE CS TO WS5.
           DISPLAY "D6 CS=[" CS "] WS5=" WS5X.
           MOVE CS TO WX7.
           DISPLAY "D7 WX7=[" WX7 "]".
           GOBACK.
       END PROGRAM G2MOV18.
      *>--- test
      *> id: pb5677_figurative_digit_to_noninteger_2002
      *> rules: [2002-GR-14.8.24.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5677 - MOVE LOW-VALUE to a noninteger numeric and a
      *> numeric-edited item, where the PROGRAM COLLATING SEQUENCE makes
      *> LOW-VALUE the digit 5 (ALPHABET ALF5 IS "5").
      *> §2002:14.8.24.3 GR4b: a figurative constant sender has "the
      *>   same number of digits as the number of digits in the
      *>   receiving operand and the figurative constant is replicated
      *>   in this item"; "if the receiving item is not an integer, the
      *>   number of digits includes both those to the right and the
      *>   left of the decimal point". The sender is thus the unsigned
      *>   integer of as many 5s as the receiver has digits, aligned by
      *>   decimal point: the fraction digits are zero, the high-order
      *>   integer digits truncate. (§2014:14.9.24.3 GR6d.3.b says the
      *>   same.) EXPECTED, line by line:
      *>  NV PIC 9(3)V99 (5 digits): 55555 is 55555.00, stored 555.00,
      *>   shown through the REDEFINES as 55500 (never 55555).
      *>  NE PIC ZZ9.99 (5 digit positions): 555.00 (never the image
      *>   555555 with its decimal point overwritten).
      *>  NEB PIC $$9.99 (4 digit positions): 5555 edits as $55.00.
      *>  NS PIC S9(3)V99 SIGN TRAILING SEPARATE (5 digits): the sender
      *>   is unsigned, so the sign is positive: 55500+.
      *>  NI PIC 9(3): 555, the integer receiver.
      *>  NP PIC 9(3)V99 COMP-3 and NB PIC 9(3)V99 COMP: 555.00 in
      *>   their own representations.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5677E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. G2HOST
           PROGRAM COLLATING SEQUENCE IS ALF5.
       SPECIAL-NAMES.
           ALPHABET ALF5 IS "5".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NV   PIC 9(3)V99.
       01 X5 REDEFINES NV PIC X(5).
       01 NE   PIC ZZ9.99.
       01 NEB  PIC $$9.99.
       01 NS   PIC S9(3)V99 SIGN TRAILING SEPARATE.
       01 XS REDEFINES NS PIC X(6).
       01 NI   PIC 9(3).
       01 NP   PIC 9(3)V99 COMP-3.
       01 NB   PIC 9(3)V99 COMP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE LOW-VALUE TO NV NE NEB NS NI NP NB.
           DISPLAY "NV=" X5 " NE=[" NE "] NEB=[" NEB "]".
           DISPLAY "NS=" XS " NI=" NI " NP=" NP " NB=" NB.
           GOBACK.
       END PROGRAM P5677E.
      *>--- test
      *> id: g2mov13_figurative_category_numeric
      *> rules: [2002-GR-14.8.24.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.24.3 GR5 - "Alphanumeric, boolean, national, and
      *>   numeric literals belong to the categories alphanumeric,
      *>   boolean, national, and numeric, respectively. The category
      *>   of figurative constants when used in the MOVE statement
      *>   depends on the category of the receiving operand as shown
      *>   in table 18". The 2002 Table 18 rows exercised here are the
      *>   ones a later edition removed: ZERO to Numeric and to
      *>   Numeric-edited is numeric; HIGH-VALUE, LOW-VALUE and QUOTE
      *>   to Numeric is alphanumeric, to Numeric-edited alphanumeric
      *>   "if usage is display" and national "if usage is national".
      *> The program collating sequences make each LOW-VALUE a digit
      *>   (§2002:12.2.5.3 GR9, §2002:12.2.6.3 GR7 and GR9): the
      *>   alphanumeric one is "5" (ALF5) and the national one N"7"
      *>   (NAT7); §2002:8.3.1.2.5.3 GR6 - a context requiring
      *>   national characters uses the national sequence. So an
      *>   alphanumeric LOW-VALUE moves as the unsigned integer 555
      *>   and a national one as 777 (§2002:14.8.24.3 GR4b 3.b),
      *>   with no EC-DATA-INCOMPATIBLE. Receivers are integers only:
      *>   the non-integer receivers are the separate GR4 lead.
      *> Line 1-3: ZERO is numeric to N, NS, NE, NN, NNE: zero, a
      *>   generated positive sign (+000), ZZ9.99 edits to "  0.00".
      *> Line 4: LOW-VALUE to N 9(3) and NI ZZ9 (display) is the
      *>   alphanumeric "5": 555 and 555.
      *> Line 5: LOW-VALUE to NN 9(3) USAGE NATIONAL is alphanumeric
      *>   (the Numeric row has no usage split): 555; to NNI ZZ9 USAGE
      *>   NATIONAL it is national: 777. Fails if the numeric-edited
      *>   national receiver takes the alphanumeric "5", or the
      *>   numeric national one the national "7".
      *> Line 6: the literal sentence - "12" (alphanumeric) to 9(3)
      *>   is the integer 12 (GR4 b) 3.c): 012; -12 (numeric) to X(3)
      *>   drops the sign (GR4 a)): "12 "; N"34" (national) to 9(3):
      *>   034; B"101" (boolean) to X(3) is its boolean value: 101.
      *> Line 7: HIGH-VALUE, QUOTE (and LOW-VALUE to NS) to numeric
      *>   and numeric-edited items are valid moves at 2002 (category
      *>   alphanumeric or national, Table 17 Yes), so they compile;
      *>   they sit on a path never taken because their content is not
      *>   numeric and the result would be undefined (GR4 b)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. G2HOST
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS ALF5
               FOR NATIONAL IS NAT7.
       SPECIAL-NAMES.
           ALPHABET ALF5 IS "5"
           ALPHABET NAT7 FOR NATIONAL IS N"7".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N    PIC 9(3).
       01 NS   PIC S9(3) SIGN LEADING SEPARATE.
       01 NE   PIC ZZ9.99.
       01 NI   PIC ZZ9.
       01 NN   PIC 9(3) USAGE NATIONAL.
       01 NNE  PIC ZZ9.99 USAGE NATIONAL.
       01 NNI  PIC ZZ9 USAGE NATIONAL.
       01 X3   PIC X(3).
       01 Y3   PIC X(3).
       01 FLG  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           MOVE ZERO TO N NS NE NN NNE.
           DISPLAY "1 N=" N " NS=" NS " NE=[" NE "]".
           DISPLAY "2 NN=" NN " NNE=[" NNE "]".
           IF N IS NUMERIC AND NS IS NUMERIC
               DISPLAY "3 ZERO-NUMERIC"
           ELSE
               DISPLAY "3 ZERO-NOT-NUMERIC"
           END-IF.
           MOVE LOW-VALUE TO N NI.
           DISPLAY "4 N=" N " NI=[" NI "]".
           MOVE LOW-VALUE TO NN NNI.
           DISPLAY "5 NN=" NN " NNI=[" NNI "]".
           MOVE "12" TO N.
           MOVE -12 TO X3.
           MOVE N"34" TO NN.
           MOVE B"101" TO Y3.
           DISPLAY "6 N=" N " X3=[" X3 "] NN=" NN " Y3=" Y3.
           IF FLG = "Y"
               MOVE HIGH-VALUE TO N NE NN NNE
               MOVE QUOTE TO N NE NN NNE
               MOVE LOW-VALUES TO NS
               MOVE HIGH-VALUES TO NS
               MOVE QUOTES TO NS
           END-IF.
           DISPLAY "7 ACCEPTED".
           GOBACK.
       END PROGRAM G2MOV13.
      *>--- test
      *> id: g2mov20_cd_move_corr_elementary
      *> rules: [2002-SR-14.8.24.2-10]
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR10 - "Identifier-3 and identifier-4 shall
      *> specify group data items and shall not be reference
      *> modified." Identifier-3 here is CE1, an elementary item of an
      *> output CD's record, so the MOVE CORRESPONDING at line 23 must
      *> be refused. The control at line 24 (the CD group CG) is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WG.
          05 CE1 PIC X(3).
       COMMUNICATION SECTION.
       CD CDO FOR OUTPUT.
       01 CG.
          05 CE1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE CORRESPONDING CE1 OF CG TO WG.
           MOVE CORRESPONDING CG TO WG.
           STOP RUN.
      *>--- test
      *> id: g2mov19_cd_move_corresponding
      *> rules: [2002-SR-14.8.24.2-10, 2002-SR-14.8.24.2-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> MOVE CORRESPONDING whose identifier-3 or identifier-4 is a
      *> group of an output CD's record (§2002:A.1.2.2 SR8, SR9; its
      *> VALUE clauses take effect, §2002:13.16.61.3 GR4). The facility
      *> draws COBOL0903. Every cite.py --check here is OK.
      *> §2002:14.8.24.2 SR10 - identifier-3 and identifier-4 are group
      *>   items, not reference modified: a CD group as sender (M1), as
      *>   receiver (M2) and both (M3) is accepted. Fails if a CD group
      *>   operand is refused. (The prohibited elementary operand is
      *>   g2mov20.)
      *> §2002:14.8.24.2 SR11 - the corresponding items of
      *>   identifier-3 are sent, those of identifier-4 receive, and
      *>   the pairs follow §2002:14.6.5: F1, F2, F7 pair (rule 1);
      *>   F3 does not (rule 2: alphabetic to numeric is "No" in
      *>   Table 17); F5 does not (rule 4: OCCURS); F6 does not
      *>   (rule 1: qualified by SUB in CG, not in WG); the FILLER and
      *>   F9 have no partner. M1S shows the sender unchanged.
      *>   M1: ABC to X(4) 'ABC ', 012 to 9(5) 00012, '77'; F3 55,
      *>   F5 ##, F6 # untouched. M2: 'hi' to X(5), 34 to 9(4) 0034,
      *>   '78Z' to X(2) '78'. M3: 'ABC  ', 0012, '77'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WG.
          05 F2 PIC 9(5) VALUE 99999.
          05 F1 PIC X(4) VALUE "####".
          05 F3 PIC 9(2) VALUE 55.
          05 F5 PIC X(2) VALUE "##".
          05 F6 PIC X VALUE "#".
          05 F7 PIC X(2) VALUE "##".
       01 WH.
          05 F1 PIC X(2) VALUE "hi".
          05 F2 PIC 9(2) VALUE 34.
          05 F7 PIC X(3) VALUE "78Z".
          05 F9 PIC X VALUE "9".
       COMMUNICATION SECTION.
       CD CDO FOR OUTPUT.
       01 CR.
          05 CG.
             10 F1 PIC X(3) VALUE "ABC".
             10 F2 PIC 9(3) VALUE 12.
             10 F3 PIC A(2) VALUE "XY".
             10 FILLER PIC X VALUE "*".
             10 F5 PIC X OCCURS 2.
             10 SUB.
                15 F6 PIC X VALUE "S".
             10 F7 PIC X(2) VALUE "77".
          05 CK.
             10 F1 PIC X(5).
             10 F2 PIC 9(4).
             10 F7 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "O" TO F5 OF CG (1) F5 OF CG (2)
           MOVE CORRESPONDING CG TO WG
           DISPLAY "M1 [" F1 OF WG "] " F2 OF WG " " F3 OF WG " "
               F5 OF WG " " F6 OF WG " " F7 OF WG
           DISPLAY "M1S " F1 OF CG F2 OF CG F3 OF CG F7 OF CG
           MOVE ALL "=" TO CK
           MOVE CORR WH TO CK
           DISPLAY "M2 [" F1 OF CK "] " F2 OF CK " " F7 OF CK
           MOVE ALL "=" TO CK
           MOVE CORR CG TO CK
           DISPLAY "M3 [" F1 OF CK "] " F2 OF CK " " F7 OF CK
           GOBACK.
       END PROGRAM G2MOV19.
      *>--- test
      *> id: g2mov03_cd_record_to_strong_group
      *> rules: [2002-SR-14.8.24.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR2 - "If identifier-2 references a strongly-
      *>   typed group item, identifier-1 shall be specified and be
      *>   described as a group item of the same type." SG is of the
      *>   strong type TS; OUTREC, a record under an output CD
      *>   (§2002:A.1.2.2 SR9), has the same layout but is not of type
      *>   TS. The MOVE is refused at its line (COBOL1533). Fails if
      *>   a same-layout CD record is taken as the same type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 TA PIC X(3).
          05 TB PIC 9(2).
       01 SG TYPE TS.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           TEXT LENGTH IS OTL.
       01 OUTREC.
          05 CA PIC X(3).
          05 CB PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE OUTREC TO SG.
           STOP RUN.
      *>--- test
      *> id: g2mov04_literal_to_strong_group
      *> rules: [2002-SR-14.8.24.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR2 - "If identifier-2 references a strongly-
      *>   typed group item, identifier-1 shall be specified and be
      *>   described as a group item of the same type." Here literal-1
      *>   is specified, not identifier-1, and the receiver SG is of
      *>   the strong type TS, so the MOVE is refused at its line.
      *>   Fails if a literal of the group's length slips past.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 TA PIC X(3).
          05 TB PIC 9(2).
       01 SG TYPE TS.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABC12" TO SG.
           STOP RUN.
      *>--- test
      *> id: g2mov01_cd_move_operands
      *> rules: [2002-SR-14.8.24.2-3, 2002-SR-14.8.24.2-4, 2002-SR-14.8.24.2-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> MOVE format 1 whose operands are communication-section items
      *> (an input CD's SYMBOLIC QUEUE and TEXT LENGTH fields, and
      *> items of the records that implicitly redefine the CD areas,
      *> §2002:A.1.2.2 SR5, SR9). The facility draws COBOL0903.
      *> §2002:14.8.24.2 SR3 - literal-1 and identifier-1 are sending
      *>   operands: their content is moved (§2002:14.8.24.3 GR1) and
      *>   they are left unchanged. Lines 2, 3, 4, 6 send a CD field
      *>   or CD record item and redisplay it; lines 1, 3, 4, 5, 7
      *>   send literals. Fails if a CD sending operand is refused,
      *>   altered, or read from the wrong positions.
      *> §2002:14.8.24.2 SR4 - identifier-2 is a receiving operand:
      *>   SQ (X(12), §2002:A.1.2.3 GR2a, TL (9(4), GR2 h), IA
      *>   (A(5)), IN4 (9(4)), OB, OB2 (1(4)) each receive; line 7
      *>   moves to a CD field and a WS item in one statement. SQ
      *>   pads to 12 (QUEUE-A + 5 spaces; XY + 10 spaces), 42 into
      *>   TL is 0042. Fails if a CD receiving operand is refused or
      *>   stored unaligned.
      *> §2002:14.8.24.2 SR7 - ZERO (boolean characters '0') and
      *>   ALL B"1" may go to the boolean record items of an output
      *>   CD: OB=0000, OB2=1111 (§2002:14.8.24.3 GR5 Table 18: ZERO
      *>   to a boolean receiver is boolean). Fails if the legal forms
      *>   are refused; the illegal SPACE is g2mov02.
      *> Record layouts keep every used item apart: INREC positions
      *>   13-17 IA, 18-21 IN4 (SQ is 1-12, TL 75-78); OUTREC 11-18.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A  PIC X(12).
       01 W-5  PIC X(5).
       01 W-B  PIC 1(4).
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IA     PIC A(5).
          05 IN4    PIC 9(4).
          05 FILLER PIC X(66).
       CD CDOUT FOR OUTPUT
           TEXT LENGTH IS OTL.
       01 OUTREC.
          05 FILLER PIC X(10).
          05 OB     PIC 1(4).
          05 OB2    PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "QUEUE-A" TO SQ.
           DISPLAY "1 SQ=[" SQ "]".
           MOVE SQ TO W-A.
           DISPLAY "2 W-A=[" W-A "] SQ=[" SQ "]".
           MOVE "ABCDE" TO IA.
           MOVE IA TO W-5.
           DISPLAY "3 IA=[" IA "] W-5=[" W-5 "]".
           MOVE 42 TO TL.
           MOVE TL TO IN4.
           DISPLAY "4 TL=" TL " IN4=" IN4.
           MOVE ZERO TO OB.
           MOVE ALL B"1" TO OB2.
           DISPLAY "5 OB=" OB " OB2=" OB2.
           MOVE OB2 TO W-B.
           DISPLAY "6 W-B=" W-B " OB2=" OB2.
           MOVE "XY" TO SQ W-A.
           DISPLAY "7 SQ=[" SQ "] W-A=[" W-A "]".
           GOBACK.
       END PROGRAM G2MOV01.
      *>--- test
      *> id: g2mov11_space_to_numeric
      *> rules: [2002-SR-14.8.24.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR5 - "The figurative constant SPACE shall
      *>   not be moved to a numeric or numeric-edited item." The MOVE
      *>   of SPACE to the numeric item N (PIC 9(3)) violates it and is
      *>   refused at the MOVE line. Fails if the compiler accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACE TO N.
           STOP RUN.
      *>--- test
      *> id: g2mov12_spaces_to_numeric_edited
      *> rules: [2002-SR-14.8.24.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR5 - "The figurative constant SPACE shall
      *>   not be moved to a numeric or numeric-edited item." SPACES
      *>   (the same figurative constant, §2002:8.3.1.2.5.3 GR1) moved to
      *>   the numeric-edited item E (PIC ZZ9.99) violates it and is
      *>   refused at the MOVE line. Fails if the compiler accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E  PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE SPACES TO E.
           STOP RUN.
      *>--- test
      *> id: g2mov14_zero_to_cd_alphabetic
      *> rules: [2002-SR-14.8.24.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR6 - "The figurative constant ZERO shall not
      *>   be moved to an alphabetic data item." IA (PIC A(5)) is an
      *>   alphabetic item of the record that implicitly redefines the
      *>   input CD area (§2002:A.1.2.2 SR5); identifier-2 may name a
      *>   communication-section item, and the rule holds there as in
      *>   any other section. MOVE ZERO TO IA is refused at the MOVE
      *>   line. Fails if the CD record item escapes the screen. The
      *>   communication facility draws the obsolete warning COBOL0903.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV14.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           SYMBOLIC QUEUE IS SQ
           TEXT LENGTH IS TL.
       01 INREC.
          05 FILLER PIC X(12).
          05 IA     PIC A(5).
          05 FILLER PIC X(70).
       PROCEDURE DIVISION.
       MAIN.
           MOVE ZERO TO IA.
           STOP RUN.
