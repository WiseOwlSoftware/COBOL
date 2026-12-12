      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3233_inspect_figurative_pattern_size
      *> rules: [SR-14.9.22.3-3, SR-14.9.22.3-6, SR-14.9.22.3-9]
      *> accept: [85]
      *>---
      *> kb/Work PB3233 - ISO 14.9.22.3 SR3, SR6 and SR9. A figurative
      *> literal-1 or literal-4 "refers to an implicit one character
      *> data item" (SR3), so SR6 / SR9 measure it as ONE character:
      *> a one-character literal-3 / literal-5 is the same size and
      *> compiles. Only a figurative literal-3 / literal-5 is exempt
      *> from the size rule (14.9.22.4 GR14 / GR22 size it at run time).
      *> Each leg fails if the size rule refuses an equal-size pair
      *> or the replacement is not applied:
      *>   X  ALL SPACE BY "Q"           "A B C " -> "AQBQCQ"
      *>   Y  CONVERTING SPACE TO "R"    "A B C " -> "ARBRCR"
      *>   Z  ALL STAR BY "-"  (STAR is the symbolic character for
      *>      ordinal 43 of the native set, "*")   -> "A-B-C-"
      *>   V  CONVERTING "AB" TO SPACE   (GR22: SPACE is two spaces)
      *>      "ABCABC" -> "  C  C"
      *>   W  ALL "AB" BY ZERO (GR14: ZERO is two zeros)
      *>      "ABCABC" -> "00C00C"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3233FP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS STAR IS 43.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "A B C ".
       01 Y PIC X(6) VALUE "A B C ".
       01 Z PIC X(6) VALUE "A*B*C*".
       01 V PIC X(6) VALUE "ABCABC".
       01 W PIC X(6) VALUE "ABCABC".
       PROCEDURE DIVISION.
       PB4305-LEAD.
           INSPECT X REPLACING ALL SPACE BY "Q".
           DISPLAY "X=[" X "]".
           INSPECT Y CONVERTING SPACE TO "R".
           DISPLAY "Y=[" Y "]".
           INSPECT Z REPLACING ALL STAR BY "-".
           DISPLAY "Z=[" Z "]".
           INSPECT V CONVERTING "AB" TO SPACE.
           DISPLAY "V=[" V "]".
           INSPECT W REPLACING ALL "AB" BY ZERO.
           DISPLAY "W=[" W "]".
           EXIT PROGRAM.
       END PROGRAM PB3233FP.
      *>--- test
      *> id: pb5646-inspect-national-group-literal
      *> rules: [SR-14.9.22.3-4]
      *> portable: unverified
      *>---
      *> ISO 14.9.22.3 SR4: "If any of identifier-1 ... references an
      *> elementary data item or literal of class boolean or national,
      *> then all shall reference a data item or literal of class boolean
      *> or national, respectively." NG is a national group, which
      *> 13.18.29.4 GR2b treats "as though it were an elementary data
      *> item of usage national and class and category national", so the
      *> alphanumeric literal "A" mixes classes: COBOL2306 (kb/Work
      *> PB5646: the group never triggered the rule and it compiled).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5646B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NA PIC N(3).
          05 NB PIC N(3).
       01 C1 PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT NG TALLYING C1 FOR ALL "A".
           STOP RUN.
      *>--- test
      *> id: pb5646-inspect-national-group-national-literal
      *> rules: [SR-14.9.22.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.22.3 SR4, the legal neighbour of
      *> pb5646-inspect-national-group-literal: a national group
      *> (13.18.29.4 GR2b: elementary, class national) with a NATIONAL
      *> literal agrees on class and is accepted. NG holds ABAAAA, so
      *> ALL N"A" tallies 5 (14.9.22.4 GR12 a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5646C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NA PIC N(3) VALUE N"ABA".
          05 NB PIC N(3) VALUE N"AAA".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT NG TALLYING C1 FOR ALL N"A".
           DISPLAY C1.
           GOBACK.
       END PROGRAM PB5646C.
      *>--- test
      *> id: pb1127-inspect-index-item-tally-counter
      *> rules: [SR-14.9.22.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB1127 - ISO 14.9.22.3 SR5 (cite.py --check 14.9.22.3 "Identifier-2 shall reference an elementary numeric data item" -> OK 5):
      *> a USAGE INDEX item is class INDEX, never numeric (8.5.2.1 Table 2), so it is not an INSPECT TALLYING
      *> counter; its storage PICTURE (category numeric, zero digits) used to pass the screen and the tally
      *> was then stored through a zero-digit profile. Expected: COBOL0847 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1127IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 N USAGE INDEX.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR ALL "A"
           STOP RUN.
      *>--- test
      *> id: pb5859-sr5-inspect-tallying-refmod-counter
      *> rules: [SR-14.9.22.3-5]
      *> portable: unverified
      *>---
      *> §2023:14.9.22.3 SR5 (cite.py --check: OK): "Identifier-2 shall
      *> reference an elementary numeric data item". A reference
      *> modification of a numeric item creates a data item of class
      *> and category alphanumeric (§2023:8.4.3.3.4 GR6), so N1 (1:2)
      *> is refused with COBOL0847 (kb/Work PB5859); it passed the
      *> binder and failed in the generated C# (CS1503). The control
      *> names N1 whole: the counter starts at 1234 and ALL "A" matches
      *> 5 times in AAXAAYA (positions 1, 2, 4, 5 and 7), so DISPLAY N1
      *> prints 1239.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5859B.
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
      *> id: pb5859-sr5-inspect-tallying-whole-counter
      *> rules: [SR-14.9.22.3-5]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> The control of pb5859-sr5-inspect-tallying-refmod-counter: the
      *> whole numeric item N1 is an elementary numeric data item. N1
      *> starts at 1234 and ALL "A" matches 5 times in AAXAAYA
      *> (positions 1, 2, 4, 5 and 7), so DISPLAY N1 prints 1239.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5859D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(7) VALUE "AAXAAYA".
       01 N1 PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       P1.
           INSPECT X TALLYING N1 FOR ALL "A".
           DISPLAY N1.
           GOBACK.
       END PROGRAM PB5859D.
      *>--- test
      *> id: pb6488-s2-inspect-tally-2002
      *> rules: [SR-14.9.22.3-5]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of pb1127-inspect-index-item-tally-counter, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB1127 - ISO 14.9.22.3 SR5 (cite.py --check 14.9.22.3 "Identifier-2 shall reference an elementary numeric data item" -> OK 5):
      *> a USAGE INDEX item is class INDEX, never numeric (8.5.2.1 Table 2), so it is not an INSPECT TALLYING
      *> counter; its storage PICTURE (category numeric, zero digits) used to pass the screen and the tally
      *> was then stored through a zero-digit profile. Expected: COBOL0847 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2INSPECTTALLY2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 N USAGE INDEX.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR ALL "A"
           STOP RUN.
      *>--- test
      *> id: pb3233-inspect-symbolic-literal1-size
      *> rules: [SR-14.9.22.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB3233 - ISO 14.9.22.3 SR6 read with SR3: a bare
      *> symbolic-character IS a figurative constant (12.3.7.4 GR11),
      *> so as literal-1 it is "an implicit one character data item"
      *> and "QR" (two characters) is not its size. It compiled clean.
      *> Expected: COBOL0846 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG3233S1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS STAR IS 43.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "A*B*C*".
       PROCEDURE DIVISION.
           INSPECT X REPLACING ALL STAR BY "QR".
           DISPLAY X.
           STOP RUN.
      *>--- test
      *> id: pb5103-inspect-replacing-identifier-size-85
      *> rules: [SR-14.9.22.3-6]
      *>---
      *> kb/Work PB5103: refused at --std 85 only.
      *> §1985:VI.6.18.3 SR7: "The size of literal-3 or the data item
      *> referenced by identifier-5 must be equal to the size of
      *> literal-1 or the data item referenced by identifier-3". WS-F
      *> is two characters and WS-T1 one, so REPLACING ALL WS-F BY
      *> WS-T1 breaks the rule at --std 85 (from 2002 the same words
      *> are GR14, the run-time EC-RANGE-INSPECT-SIZE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG5103A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X  PIC X(6) VALUE "ABCDAB".
       01  WS-F  PIC XX VALUE "AB".
       01  WS-T1 PIC X VALUE "0".
       01  WS-T2 PIC XX VALUE "00".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X REPLACING ALL WS-F BY WS-T1.
           DISPLAY WS-X.
           STOP RUN.
      *>--- test
      *> id: pb5141-inspect-replacing-literal-identifier-size-85
      *> rules: [SR-14.9.22.3-6]
      *>---
      *> kb/Work PB5141: refused at --std 85 only, and the diagnostic
      *> names each operand by what it is. §1985:VI.6.18.3 SR7: "The
      *> size of literal-3 or the data item referenced by identifier-5
      *> must be equal to the size of literal-1 or the data item
      *> referenced by identifier-3". Here literal-1 is "AB", two
      *> characters, and identifier-5 is WS-T1, one, so the statement
      *> breaks the rule; the message calls the first a literal-1 and
      *> the second an identifier-5, never a data item a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG5141.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X  PIC X(6) VALUE "ABCDAB".
       01  WS-T1 PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X REPLACING ALL "AB" BY WS-T1.
           DISPLAY WS-X.
           STOP RUN.
      *>--- test
      *> id: pb5103_inspect_identifier_sizes_match
      *> rules: [SR-14.9.22.3-6, SR-14.9.22.3-7, SR-14.9.22.3-9]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5103, PB5089. The identifier forms of INSPECT's
      *> size rules that every edition ACCEPTS.
      *> §1985:VI.6.18.3 SR7: "The size of literal-3 or the data item
      *> referenced by identifier-5 must be equal to the size of
      *> literal-1 or the data item referenced by identifier-3."
      *> SR8: "When the CHARACTERS phrase is used, literal-3 or the
      *> size of the data item referenced by identifier-5 must be one
      *> character in length." SR9 is the CONVERTING twin of SR7.
      *> SR10: "The same character must not appear more than once
      *> either in literal-4 or in the data item referenced by
      *> identifier-6." Each statement keeps the rule, so every
      *> edition compiles it; --std 85 refuses the mis-sized forms
      *> (the pb5103-inspect-*-85 and pb5089-inspect-*-85 tests).
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES, NOT FROM A RUN:
      *>  L1: WS-F (two characters) and WS-T2 (two) are equal in
      *>      size, so ALL "AB" -> "00" in "ABCDAB": 00CD00.
      *>  L2: WS-ONE is one character; CHARACTERS BY "*" BEFORE
      *>      INITIAL "D" replaces the three characters before the
      *>      first D of "ABCDAB": ***DAB.
      *>  L3: WS-CF and WS-CT are two characters each, so CONVERTING
      *>      "AB" TO "XY" over "ABCD": XYCD.
      *>  L4: literal-4 "ABC" repeats no character; "ABCABC" converts
      *>      to XYZXYZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5103A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X   PIC X(6) VALUE "ABCDAB".
       01  WS-Y   PIC X(6) VALUE "ABCDAB".
       01  WS-Z   PIC X(4) VALUE "ABCD".
       01  WS-W   PIC X(6) VALUE "ABCABC".
       01  WS-F   PIC XX VALUE "AB".
       01  WS-T2  PIC XX VALUE "00".
       01  WS-ONE PIC X VALUE "*".
       01  WS-CF  PIC XX VALUE "AB".
       01  WS-CT  PIC XX VALUE "XY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X REPLACING ALL WS-F BY WS-T2.
           DISPLAY "L1=" WS-X.
           INSPECT WS-Y REPLACING CHARACTERS BY WS-ONE
               BEFORE INITIAL "D".
           DISPLAY "L2=" WS-Y.
           INSPECT WS-Z CONVERTING WS-CF TO WS-CT.
           DISPLAY "L3=" WS-Z.
           INSPECT WS-W CONVERTING "ABC" TO "XYZ".
           DISPLAY "L4=" WS-W.
           EXIT PROGRAM.
       END PROGRAM PB5103A.
      *>--- test
      *> id: pb5103-inspect-characters-identifier-size-85
      *> rules: [SR-14.9.22.3-7]
      *>---
      *> kb/Work PB5103: refused at --std 85 only.
      *> §1985:VI.6.18.3 SR8: "When the CHARACTERS phrase is used,
      *> literal-3 or the size of the data item referenced by
      *> identifier-5 must be one character in length". WS-T2 is two
      *> characters, so CHARACTERS BY WS-T2 breaks the rule at --std
      *> 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG5103B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X  PIC X(6) VALUE "ABCDAB".
       01  WS-F  PIC XX VALUE "AB".
       01  WS-T1 PIC X VALUE "0".
       01  WS-T2 PIC XX VALUE "00".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X REPLACING CHARACTERS BY WS-T2.
           DISPLAY WS-X.
           STOP RUN.
