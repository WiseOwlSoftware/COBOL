      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_4_5_2
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> §1985:VI.4.5.2 (THE SPECIAL-NAMES PARAGRAPH). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPNAMES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1
           ALPHABET REV IS "Z" THRU "A"
           SYMBOLIC CHARACTERS STAR CROSS ARE 43 44 IN ASC
           CLASS HEX-DIGIT IS "0" THRU "9" "A" THRU "F"
           CLASS VOWEL IS "AEIOU"
           CURRENCY SIGN IS "L"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(4) VALUE "0F9A".
       01  WS-V PIC X(3) VALUE "AEI".
       01  WS-S PIC X(3) VALUE ALL STAR.
       01  WS-P PIC X VALUE CROSS.
       01  WS-M PIC L9,99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A IS HEX-DIGIT
               DISPLAY "A HEX"
           ELSE
               DISPLAY "A NOT HEX".
           IF WS-V IS VOWEL
               DISPLAY "V VOWEL"
           ELSE
               DISPLAY "V NOT VOWEL".
           DISPLAY WS-S WS-P.
           MOVE 1,5 TO WS-M.
           DISPLAY WS-M.
           EXIT PROGRAM.
       END PROGRAM SPNAMES.
      *>--- test
      *> id: pb5171-currency-sign-twice-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5171. §1985:VI.4.5.2 prints "[CURRENCY SIGN IS literal-6]"
      *> with no ellipsis, and §1985:IV.2.1.5: the ellipsis "represents the
      *> position at which the user elects repetition" (cite.py: OK). So the
      *> COBOL-85 paragraph takes one CURRENCY SIGN clause: the second, at
      *> line 19, is refused COBOL2423. From 2002 the clause carries an
      *> ellipsis (pb5171-currency-sign-twice accepts it there).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5171C2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "L"
           CURRENCY SIGN IS "M".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM PIC L99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO A-ITEM.
           DISPLAY A-ITEM.
           STOP RUN.
      *>--- test
      *> id: pb5171-special-names-out-of-order-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5171. §1985:VI.4.5.2 prints the switch entries, then the
      *> ALPHABET, SYMBOLIC CHARACTERS and CLASS clauses, then CURRENCY SIGN,
      *> then DECIMAL-POINT, and §1985:IV.2.1: "Clauses must be written in
      *> the sequence given in the general formats" (cite.py: OK). The second
      *> CLASS clause, line 23, follows the CURRENCY SIGN clause of line 22,
      *> which the format prints after every CLASS clause: refused COBOL2987
      *> there. Two CLASS clauses are the format's ellipsis; only the place
      *> of the second is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5171OO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS NATIVE
           CLASS VOWEL IS "AEIOU"
           CURRENCY SIGN IS "L"
           CLASS DIGIT IS "0" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ITEM PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-ITEM IS VOWEL DISPLAY "VOWEL" END-IF.
           STOP RUN.
      *>--- test
      *> id: g85_f06_04
      *> rules: [1985-GR-VI.4.5.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> §1985:VI.4.5.4 GR1 - every clause of the container's
      *>   SPECIAL-NAMES paragraph applies to the contained program
      *>   G85F0604I (which has no SPECIAL-NAMES of its own), and the
      *>   container's switch condition-names SW1-ON and SW1-OFF are
      *>   referenced from it.
      *> Lines and the clause each pins (each fails if the contained
      *> program sees the default instead of the container's clause):
      *>   DP=    DECIMAL-POINT IS COMMA (the literal 12,5 and the
      *>          edited picture Z9,99)
      *>   CUR=   CURRENCY SIGN IS "#" with DECIMAL-POINT IS COMMA
      *>   CLASS= CLASS HEXDIG
      *>   SYM=   SYMBOLIC CHARACTERS STAR IS 1 IN PUNCT (the first
      *>          character of the alphabet PUNCT, "*")
      *>   SW=    SWITCH-1 IS SW1 with its ON/OFF condition-names, set
      *>          by format 3 SET through the container's mnemonic-name
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0604.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XX.
       OBJECT-COMPUTER. XX.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF
           ALPHABET PUNCT IS "*" "-"
           SYMBOLIC CHARACTERS STAR IS 1 IN PUNCT
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F"
           CURRENCY SIGN IS "#"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DUMMY PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "G85F0604I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0604I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-E   PIC Z9,99.
       01  WS-ED  PIC ##.##9,99.
       01  WS-X   PIC X(4) VALUE "0A9F".
       01  WS-S   PIC X(3).
       PROCEDURE DIVISION.
       P-INNER.
           MOVE 12,5 TO WS-E.
           DISPLAY "DP=" WS-E.
           MOVE 1234,5 TO WS-ED.
           DISPLAY "CUR=" WS-ED.
           IF WS-X IS HEXDIG
               DISPLAY "CLASS 0A9F=YES"
           ELSE
               DISPLAY "CLASS 0A9F=NO".
           MOVE ALL STAR TO WS-S.
           DISPLAY "SYM=" WS-S.
           SET SW1 TO ON.
           IF SW1-ON
               DISPLAY "SW AFTER ON=ON"
           ELSE
               DISPLAY "SW AFTER ON=OFF".
           SET SW1 TO OFF.
           IF SW1-OFF
               DISPLAY "SW AFTER OFF=OFF"
           ELSE
               DISPLAY "SW AFTER OFF=ON".
           EXIT PROGRAM.
       END PROGRAM G85F0604I.
       END PROGRAM G85F0604.
      *>--- test
      *> id: 1985-GR-VI_4_5_4-10
      *> rules: [1985-GR-VI.4.5.4-10]
      *> accept: [85]
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> §1985:VI.4.5.4 GR10 (THE SPECIAL-NAMES PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witness-drafting
      *> pass (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-65 SYM-66 SYM-67 SYM-68 SYM-69
               ARE 65 66 67 68 69
           CLASS VOWEL IS "AEIOU"
           CLASS LOW-LETTER IS "A" THRU "E"
           CLASS HIGH-DIGIT IS "9" THROUGH "5"
           CLASS MIXED IS "X" "0" THRU "3" "YZ"
           CLASS ORD-ONE IS 66
           CLASS ORD-RANGE IS 68 THRU 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-5       PIC X(5).
       01  WS-1       PIC X.
       01  WS-RESULT  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "UOIEA" TO WS-5.
           IF WS-5 IS VOWEL MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "UOIEA VOWEL " WS-RESULT.
           MOVE "AEIOX" TO WS-5.
           IF WS-5 IS VOWEL MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "AEIOX VOWEL " WS-RESULT.
           IF WS-5 IS NOT VOWEL MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "AEIOX NOT VOWEL " WS-RESULT.
           MOVE "AE IO" TO WS-5.
           IF WS-5 IS VOWEL MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "AE IO VOWEL " WS-RESULT.
           MOVE "EAEAE" TO WS-5.
           IF WS-5 IS LOW-LETTER MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "EAEAE LOW-LETTER " WS-RESULT.
           MOVE "59595" TO WS-5.
           IF WS-5 IS HIGH-DIGIT MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "59595 HIGH-DIGIT " WS-RESULT.
           MOVE "ZY3X0" TO WS-5.
           IF WS-5 IS MIXED MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ZY3X0 MIXED " WS-RESULT.
           MOVE SYM-66 TO WS-1.
           IF WS-1 IS ORD-ONE MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ORDINAL 66 ORD-ONE " WS-RESULT.
           MOVE SYM-65 TO WS-1.
           IF WS-1 IS ORD-ONE MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ORDINAL 65 ORD-ONE " WS-RESULT.
           MOVE SYM-67 TO WS-1.
           IF WS-1 IS ORD-ONE MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ORDINAL 67 ORD-ONE " WS-RESULT.
           MOVE SYM-65 TO WS-1.
           IF WS-1 IS ORD-RANGE MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ORDINAL 65 ORD-RANGE " WS-RESULT.
           MOVE SYM-66 TO WS-1.
           IF WS-1 IS ORD-RANGE MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ORDINAL 66 ORD-RANGE " WS-RESULT.
           MOVE SYM-67 TO WS-1.
           IF WS-1 IS ORD-RANGE MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ORDINAL 67 ORD-RANGE " WS-RESULT.
           MOVE SYM-68 TO WS-1.
           IF WS-1 IS ORD-RANGE MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ORDINAL 68 ORD-RANGE " WS-RESULT.
           MOVE SYM-69 TO WS-1.
           IF WS-1 IS ORD-RANGE MOVE "TRUE" TO WS-RESULT
               ELSE MOVE "FALSE" TO WS-RESULT.
           DISPLAY "ORDINAL 69 ORD-RANGE " WS-RESULT.
           EXIT PROGRAM.
       END PROGRAM CLSNAME.
      *>--- test
      *> id: 1985-GR-VI_4_5_4-11
      *> rules: [1985-GR-VI.4.5.4-11]
      *> accept: [85]
      *>---
      *> §1985:VI.4.5.4 GR11 (THE SPECIAL-NAMES PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "L".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC L99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO WS-AMT.
           DISPLAY WS-AMT.
           EXIT PROGRAM.
       END PROGRAM CURTST.
      *>--- test
      *> id: pb5173_currency_sign_e_at_85
      *> rules: [1985-GR-VI.4.5.4-11]
      *> accept: [85]
      *>---
      *> kb/Work PB5173. §1985:VI.4.5.4 GR11: literal-6 "may be any
      *> character from the computer's character set except" the
      *> digits, "the uppercase letters A, B, C, D, P, R, S, V, X, Z;
      *> the lowercase letters a through z; or the space" and
      *> * + - , . ; ( ) " = /. E is not in the 1985 list (it is a
      *> picture symbol only from COBOL-2002, whose §2023:12.3.7.3
      *> SR22 excludes it), so it is the currency symbol here, in a
      *> fixed leading and a floating position (COBOL-85 has no trailing
      *> one, §1985:VI.5.9.5 GR6, kb/Work PB5175). A
      *> compiler applying the 2002 list refuses the clause; one that
      *> reads E as its 2002 picture symbol refuses the PICTUREs.
      *> Expected (§1985 editing): 5 -> E05; 12.50 -> " E12.50"
      *> (floating, two digit positions).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5173E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "E".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC E99.
       01  W2 PIC EEE9.99.
       01  V  PIC 9(3)V99 VALUE 12.5.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W1.
           MOVE V TO W2.
           DISPLAY "[" W1 "][" W2 "]".
           EXIT PROGRAM.
       END PROGRAM PB5173E.
      *>--- test
      *> id: pb5173_currency_sign_lowercase_refused_at_85
      *> rules: [1985-GR-VI.4.5.4-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5173. §1985:VI.4.5.4 GR11 excludes "the lowercase
      *> letters a through z" from literal-6, so CURRENCY SIGN IS "m"
      *> is refused at 85 (COBOL0891, line 18). From COBOL-2002 only
      *> the lowercase equivalents of A B C D E N P R S V X Z are
      *> excluded (§2023:12.3.7.3 SR22), and "m" is legal there. A
      *> compiler applying the 2002 list at 85 accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5173M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "m".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC m99.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
      *>--- test
      *> id: pb5173_currency_sign_n_at_85
      *> rules: [1985-GR-VI.4.5.4-11]
      *> accept: [85]
      *>---
      *> kb/Work PB5173. §1985:VI.4.5.4 GR11: literal-6 "may be any
      *> character from the computer's character set except" the
      *> digits, "the uppercase letters A, B, C, D, P, R, S, V, X, Z;
      *> the lowercase letters a through z; or the space" and
      *> * + - , . ; ( ) " = /. N is not in the 1985 list (it is a
      *> picture symbol only from COBOL-2002, whose §2023:12.3.7.3
      *> SR22 excludes it), so it is the currency symbol here, in a
      *> fixed leading and a floating position (COBOL-85 has no trailing
      *> one, §1985:VI.5.9.5 GR6, kb/Work PB5175). A
      *> compiler applying the 2002 list refuses the clause; one that
      *> reads N as its 2002 picture symbol refuses the PICTUREs.
      *> Expected (§1985 editing): 5 -> N05; 12.50 -> " N12.50"
      *> (floating, two digit positions).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5173N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "N".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC N99.
       01  W2 PIC NNN9.99.
       01  V  PIC 9(3)V99 VALUE 12.5.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W1.
           MOVE V TO W2.
           DISPLAY "[" W1 "][" W2 "]".
           EXIT PROGRAM.
       END PROGRAM PB5173N.
      *>--- test
      *> id: g85_bf08_01
      *> rules: [1985-GR-VI.4.5.4-12]
      *> accept: [85]
      *>---
      *> §1985:VI.4.5.4 GR12 - "The clause DECIMAL-POINT IS COMMA means
      *> that the functions of comma and period are exchanged in the
      *> character-string of the PICTURE clause and in numeric literals."
      *> Both halves are pinned; every expected line is derived from the
      *> 1985 text, not measured.
      *> NUMERIC LITERALS: 1234,56 / 0,44 / 1234,99 / 2,5 / 7,5 carry a
      *> decimal comma. Each value of the 9(4)V99 item is shown through
      *> WS-F PIC 9(4),99, whose comma is the actual decimal point
      *> (§1985:VI.5.9.5 GR5 under the exchange), because the 1985
      *> DISPLAY leaves the conversion of an unedited item to the
      *> implementor (§1985:VI.6.10.4 GR1): N1=[1234,56] (MOVE 1234,56),
      *> N2=[1235,00] (ADD 0,44), GT (1235.00 > 1234,99), N3=[0007,50]
      *> (2,5 * 3). A compiler that read the comma as a separator or
      *> ignored it would hold 123456, 44 or 25 as integers and fail
      *> each leg.
      *> PICTURE: §1985:VI.5.9.4 GR8d "the rules for the period apply to
      *> the comma and the rules for the comma apply to the period", so
      *> in Z.ZZ9,99 the period is simple insertion (§1985:VI.5.9.5 GR4)
      *> and the comma is the decimal point (§1985:VI.5.9.5 GR5):
      *> E1=[1.235,00]; with 7,5 the period lies inside the suppression
      *> string (§1985:VI.5.9.5 GR8 "Any of the simple insertion
      *> characters embedded in the string of symbols ... are part of the
      *> string") so E2=[    7,50]. In 99.999 the period is NOT a
      *> decimal point, so the item has five integer digits:
      *> MOVE 12345 gives G=[12.345] (without the exchange it would be
      *> two integer digits and 45.000).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0801.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(4)V99.
       01  WS-E PIC Z.ZZ9,99.
       01  WS-G PIC 99.999.
       01  WS-F PIC 9(4),99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1234,56 TO WS-N.
           MOVE WS-N TO WS-F.
           DISPLAY "N1=[" WS-F "]".
           ADD 0,44 TO WS-N.
           MOVE WS-N TO WS-F.
           DISPLAY "N2=[" WS-F "]".
           IF WS-N > 1234,99
               DISPLAY "GT"
           ELSE
               DISPLAY "NOT-GT".
           MOVE WS-N TO WS-E.
           DISPLAY "E1=[" WS-E "]".
           MOVE 7,5 TO WS-E.
           DISPLAY "E2=[" WS-E "]".
           MOVE 12345 TO WS-G.
           DISPLAY "G=[" WS-G "]".
           COMPUTE WS-N = 2,5 * 3.
           MOVE WS-N TO WS-F.
           DISPLAY "N3=[" WS-F "]".
           EXIT PROGRAM.
       END PROGRAM G85BF0801.
      *>--- test
      *> id: 1985-GR-VI_4_5_4-4
      *> rules: [1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.4 GR4 (THE SPECIAL-NAMES PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-MACHINE.
       OBJECT-COMPUTER. ANY-MACHINE
           PROGRAM COLLATING SEQUENCE IS ALPHA.
       SPECIAL-NAMES.
           ALPHABET ALPHA IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "A".
       01  Y PIC X VALUE "B".
       01  Z PIC X VALUE "1".
       PROCEDURE DIVISION.
       P1.
           IF Y < X
               DISPLAY "B-LOW"
           ELSE
               DISPLAY "B-HIGH".
           IF Z > X
               DISPLAY "1-HIGH"
           ELSE
               DISPLAY "1-LOW".
           EXIT PROGRAM.
       END PROGRAM ALPHTST.
      *>--- test
      *> id: g85_bf03_02
      *> rules: [1985-GR-VI.4.5.4-5, 1985-GR-VI.4.5.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.4.5.4 GR5 - when more than one character has the
      *> highest position in the program collating sequence, the LAST
      *> one specified is HIGH-VALUE; GR6 - when more than one has the
      *> lowest, the FIRST one specified is LOW-VALUE. AL names every
      *> native character once (ordinals 1-65536); its first position
      *> is "B" ALSO "A" and its last 65536 ALSO "Z" (GR4d 6: ALSO
      *> shares one position). LOW-VALUE is therefore "B" (not "A")
      *> and HIGH-VALUE "Z" (not the character of native ordinal
      *> 65536); taking the other member of either tie fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0302.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" ALSO "A" 1 THRU 65 68 THRU 90
               92 THRU 65535 65536 ALSO "Z".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X2 PIC X(2).
       PROCEDURE DIVISION.
       P1.
           MOVE LOW-VALUES TO X2.
           DISPLAY "LV=" X2.
           MOVE HIGH-VALUES TO X2.
           DISPLAY "HV=" X2.
           DISPLAY "LV1=" LOW-VALUE " HV1=" HIGH-VALUE.
           EXIT PROGRAM.
       END PROGRAM G85BF0302.
