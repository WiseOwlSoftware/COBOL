*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5686-universal-name-binding-below-2002
*> rules: [2002-GR-14.8.22.3-7]
*> portable: unverified
*>---
      *> The edition floor of pb5686_universal_name_binding: OO is COBOL 2002, so this program is refused at --std 85.
      *> kb/Work PB5686 - at COBOL-2002 an INVOKE through a UNIVERSAL object reference binds the method by its NAME.
      *> 9.3.5: "if a method with the method-name specified in the invocation is defined in the class of the object,
      *> that method is bound" - there is no signature match (that is 2014's 9.3.6). Only a name found in no class
      *> sets EC-OO-METHOD (14.8.22.3 GR7b: "the EC-OO-METHOD exception condition is set to exist, the method is not
      *> activated"). The bound method's formal parameters then owe 14.7's conformance (14.8.22.3 GR7c): "the rules
      *> for conformance specified in 14.7, Conformance for parameters and returning items, apply. If a violation of
      *> these rules is detected, the EC-OO-UNIVERSAL exception condition is set to exist".
      *> 14.7.1.1 rule 1: "If the argument is passed by reference, that argument or the formal parameter corresponding
      *> to that argument shall be an alphanumeric group item or an elementary item of category alphanumeric, and the
      *> formal parameter shall be described with the same number or a smaller number of bytes as the corresponding
      *> argument"; the strongly-typed sentence: "If either the formal parameter or the corresponding argument is a
      *> strongly-typed group item, both shall be of the same type". 14.7.1: "The number of arguments in the
      *> activating element shall be equal to the number of formal parameters in the activated element".
      *> 14.7.1.2.1 (elementary items passed by reference): "the definition of the formal parameter and the definition
      *> of the argument shall have the same BLANK WHEN ZERO, JUSTIFIED, PICTURE, USAGE, and SIGN clauses"; "A national
      *> group item matches an elementary data item of usage national described with the same number of national
      *> character positions". 14.7.2.1: a returning group conforms to an alphanumeric item of the same length.
      *> The 2014 and 2023 answer for the same pairs is the golden 9.3.6-Method-invocation/pb480_universal_match_relations
      *> (a method whose signature does not match is not bound there: EC-OO-METHOD).
      *> DERIVATION:
      *>   TN  N(3) into N(3): binds, conforms                         -> TN:ABC, a=XYZ
      *>   TB  1(4) into 1(4)                                          -> TB:1010, b=0101
      *>   TE  ZZ9.99 holding 12.5 into ZZ9.99                         -> TE: 12.50, e=  3.25
      *>   TL  LOCALE IS US SIZE 8 into LOCALE IS US2 SIZE 8, both "en-US" -> TL:  $10.00
      *>   TP  8-character group into a 4-character group: rule 1      -> TP:ABCD, p=WXYZEFGH
      *>   TW  4-character group into an 8-character group: rule 1 violated -> EC-OO-UNIVERSAL
      *>   TQ  3-position national group into a 4-position one: not the same positions -> EC-OO-UNIVERSAL
      *>   TG  PIC X(4) into a 4-byte group formal: rule 1 holds       -> TG:ABCD
      *>   TX  4-byte group into a PIC X(4) formal: rule 1 holds       -> TX:ABCD
      *>   TS  strong group of an equivalent type -> TS:WXYZ; a plain group: not the same type -> EC-OO-UNIVERSAL
      *>   TR  a 4-character group returned into PIC X(4)              -> r=RRRR
      *>   TC  an object reference described C5686A returned into a universal one -> SAME
      *>   TN with no argument: 14.7.1's count                          -> EC-OO-UNIVERSAL
      *>   NOSUCH: a name found in no class                             -> EC-OO-METHOD
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5686A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       REPOSITORY.
           CLASS C5686A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 S1 PIC X(4).
       01 U  USAGE OBJECT REFERENCE.
       01 R  USAGE OBJECT REFERENCE.
       01 A  PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 B  PIC 1(4) VALUE B"1010".
       01 E  PIC ZZ9.99.
       01 LV PIC $Z9.99 LOCALE IS US SIZE IS 8.
       01 P.
          05 P1 PIC X(8) VALUE "ABCDEFGH".
       01 W.
          05 W1 PIC X(4) VALUE "ABCD".
       01 Q GROUP-USAGE NATIONAL.
          05 Q1 PIC N(3) VALUE N"ABC".
       01 X  PIC X(4) VALUE "ABCD".
       01 SV TYPE ST-T.
       01 RX PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 12.5 TO E
           MOVE 10 TO LV
           INVOKE C5686A "NEW" RETURNING U
           INVOKE U "TN" USING A
           DISPLAY "a=" A
           INVOKE U "TB" USING B
           DISPLAY "b=" B
           INVOKE U "TE" USING E
           DISPLAY "e=" E
           INVOKE U "TL" USING LV
           INVOKE U "TP" USING P
           DISPLAY "p=" P
           INVOKE U "TW" USING W
           INVOKE U "TQ" USING Q
           INVOKE U "TG" USING X
           INVOKE U "TX" USING W
           MOVE "WXYZ" TO S1 OF SV
           INVOKE U "TS" USING SV
           INVOKE U "TS" USING W
           INVOKE U "TR" RETURNING RX
           DISPLAY "r=" RX
           INVOKE U "TC" RETURNING R
           IF R = U DISPLAY "SAME" ELSE DISPLAY "OTHER" END-IF
           INVOKE U "TN"
           INVOKE U "NOSUCH"
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB5686A.

       IDENTIFICATION DIVISION.
       CLASS-ID. C5686A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US2 IS "en-US".
       REPOSITORY.
           CLASS BASE
           CLASS C5686A.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 S1 PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. TN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION USING LN.
           DISPLAY "TN:" LN
           MOVE N"XYZ" TO LN.
       END METHOD TN.
       METHOD-ID. TB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(4).
       PROCEDURE DIVISION USING LB.
           DISPLAY "TB:" LB
           MOVE B"0101" TO LB.
       END METHOD TB.
       METHOD-ID. TE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LE PIC ZZ9.99.
       PROCEDURE DIVISION USING LE.
           DISPLAY "TE:" LE
           MOVE 3.25 TO LE.
       END METHOD TE.
       METHOD-ID. TL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LL PIC $Z9.99 LOCALE IS US2 SIZE IS 8.
       PROCEDURE DIVISION USING LL.
           DISPLAY "TL:" LL.
       END METHOD TL.
       METHOD-ID. TP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP.
          05 LP1 PIC X(4).
       PROCEDURE DIVISION USING LP.
           DISPLAY "TP:" LP
           MOVE "WXYZ" TO LP.
       END METHOD TP.
       METHOD-ID. TW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LW.
          05 LW1 PIC X(8).
       PROCEDURE DIVISION USING LW.
           DISPLAY "TW:" LW.
       END METHOD TW.
       METHOD-ID. TQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LQ GROUP-USAGE NATIONAL.
          05 LQ1 PIC N(4).
       PROCEDURE DIVISION USING LQ.
           DISPLAY "TQ:" LQ.
       END METHOD TQ.
       METHOD-ID. TG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LG1 PIC X(4).
       PROCEDURE DIVISION USING LG.
           DISPLAY "TG:" LG.
       END METHOD TG.
       METHOD-ID. TX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING LX.
           DISPLAY "TX:" LX.
       END METHOD TX.
       METHOD-ID. TS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS TYPE ST-T.
       PROCEDURE DIVISION USING LS.
           DISPLAY "TS:" S1 OF LS.
       END METHOD TS.
       METHOD-ID. TR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR.
          05 LR1 PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
           MOVE "RRRR" TO LR1.
       END METHOD TR.
       METHOD-ID. TC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC USAGE OBJECT REFERENCE C5686A.
       PROCEDURE DIVISION RETURNING LC.
           SET LC TO SELF.
       END METHOD TC.
       END OBJECT.
       END CLASS C5686A.
*>--- test
*> id: pb5686_universal_name_binding
*> rules: [2002-GR-14.8.22.3-7]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB5686 - at COBOL-2002 an INVOKE through a UNIVERSAL object reference binds the method by its NAME.
      *> 9.3.5: "if a method with the method-name specified in the invocation is defined in the class of the object,
      *> that method is bound" - there is no signature match (that is 2014's 9.3.6). Only a name found in no class
      *> sets EC-OO-METHOD (14.8.22.3 GR7b: "the EC-OO-METHOD exception condition is set to exist, the method is not
      *> activated"). The bound method's formal parameters then owe 14.7's conformance (14.8.22.3 GR7c): "the rules
      *> for conformance specified in 14.7, Conformance for parameters and returning items, apply. If a violation of
      *> these rules is detected, the EC-OO-UNIVERSAL exception condition is set to exist".
      *> 14.7.1.1 rule 1: "If the argument is passed by reference, that argument or the formal parameter corresponding
      *> to that argument shall be an alphanumeric group item or an elementary item of category alphanumeric, and the
      *> formal parameter shall be described with the same number or a smaller number of bytes as the corresponding
      *> argument"; the strongly-typed sentence: "If either the formal parameter or the corresponding argument is a
      *> strongly-typed group item, both shall be of the same type". 14.7.1: "The number of arguments in the
      *> activating element shall be equal to the number of formal parameters in the activated element".
      *> 14.7.1.2.1 (elementary items passed by reference): "the definition of the formal parameter and the definition
      *> of the argument shall have the same BLANK WHEN ZERO, JUSTIFIED, PICTURE, USAGE, and SIGN clauses"; "A national
      *> group item matches an elementary data item of usage national described with the same number of national
      *> character positions". 14.7.2.1: a returning group conforms to an alphanumeric item of the same length.
      *> The 2014 and 2023 answer for the same pairs is the golden 9.3.6-Method-invocation/pb480_universal_match_relations
      *> (a method whose signature does not match is not bound there: EC-OO-METHOD).
      *> DERIVATION:
      *>   TN  N(3) into N(3): binds, conforms                         -> TN:ABC, a=XYZ
      *>   TB  1(4) into 1(4)                                          -> TB:1010, b=0101
      *>   TE  ZZ9.99 holding 12.5 into ZZ9.99                         -> TE: 12.50, e=  3.25
      *>   TL  LOCALE IS US SIZE 8 into LOCALE IS US2 SIZE 8, both "en-US" -> TL:  $10.00
      *>   TP  8-character group into a 4-character group: rule 1      -> TP:ABCD, p=WXYZEFGH
      *>   TW  4-character group into an 8-character group: rule 1 violated -> EC-OO-UNIVERSAL
      *>   TQ  3-position national group into a 4-position one: not the same positions -> EC-OO-UNIVERSAL
      *>   TG  PIC X(4) into a 4-byte group formal: rule 1 holds       -> TG:ABCD
      *>   TX  4-byte group into a PIC X(4) formal: rule 1 holds       -> TX:ABCD
      *>   TX  8-byte group into the PIC X(4) formal: it shares the leading 4 bytes (2023 14.2.3 GR8) -> TX:1234
      *>   TJ  8-byte group into a PIC X(4) JUSTIFIED RIGHT formal: JUSTIFIED is category alphanumeric, so rule 1
      *>       holds the same; MOVE "QR" right-justifies into the 4 shared bytes, the rest survives
      *>                                                               -> TJ:1234, j8=  QRWXYZ
      *>   TS  strong group of an equivalent type -> TS:WXYZ; a plain group: not the same type -> EC-OO-UNIVERSAL
      *>   TR  a 4-character group returned into PIC X(4)              -> r=RRRR
      *>   TC  an object reference described C5686A returned into a universal one -> SAME
      *>   TN with no argument: 14.7.1's count                          -> EC-OO-UNIVERSAL
      *>   NOSUCH: a name found in no class                             -> EC-OO-METHOD
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5686A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       REPOSITORY.
           CLASS C5686A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 S1 PIC X(4).
       01 U  USAGE OBJECT REFERENCE.
       01 R  USAGE OBJECT REFERENCE.
       01 A  PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 B  PIC 1(4) VALUE B"1010".
       01 E  PIC ZZ9.99.
       01 LV PIC $Z9.99 LOCALE IS US SIZE IS 8.
       01 P.
          05 P1 PIC X(8) VALUE "ABCDEFGH".
       01 W.
          05 W1 PIC X(4) VALUE "ABCD".
       01 Q GROUP-USAGE NATIONAL.
          05 Q1 PIC N(3) VALUE N"ABC".
       01 X  PIC X(4) VALUE "ABCD".
       01 J8.
          05 J81 PIC X(8) VALUE "1234WXYZ".
       01 SV TYPE ST-T.
       01 RX PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 12.5 TO E
           MOVE 10 TO LV
           INVOKE C5686A "NEW" RETURNING U
           INVOKE U "TN" USING A
           DISPLAY "a=" A
           INVOKE U "TB" USING B
           DISPLAY "b=" B
           INVOKE U "TE" USING E
           DISPLAY "e=" E
           INVOKE U "TL" USING LV
           INVOKE U "TP" USING P
           DISPLAY "p=" P
           INVOKE U "TW" USING W
           INVOKE U "TQ" USING Q
           INVOKE U "TG" USING X
           INVOKE U "TX" USING W
           INVOKE U "TX" USING J8
           INVOKE U "TJ" USING J8
           DISPLAY "j8=" J8
           MOVE "WXYZ" TO S1 OF SV
           INVOKE U "TS" USING SV
           INVOKE U "TS" USING W
           INVOKE U "TR" RETURNING RX
           DISPLAY "r=" RX
           INVOKE U "TC" RETURNING R
           IF R = U DISPLAY "SAME" ELSE DISPLAY "OTHER" END-IF
           INVOKE U "TN"
           INVOKE U "NOSUCH"
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB5686A.

       IDENTIFICATION DIVISION.
       CLASS-ID. C5686A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US2 IS "en-US".
       REPOSITORY.
           CLASS BASE
           CLASS C5686A.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 S1 PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. TN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION USING LN.
           DISPLAY "TN:" LN
           MOVE N"XYZ" TO LN.
       END METHOD TN.
       METHOD-ID. TB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(4).
       PROCEDURE DIVISION USING LB.
           DISPLAY "TB:" LB
           MOVE B"0101" TO LB.
       END METHOD TB.
       METHOD-ID. TE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LE PIC ZZ9.99.
       PROCEDURE DIVISION USING LE.
           DISPLAY "TE:" LE
           MOVE 3.25 TO LE.
       END METHOD TE.
       METHOD-ID. TL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LL PIC $Z9.99 LOCALE IS US2 SIZE IS 8.
       PROCEDURE DIVISION USING LL.
           DISPLAY "TL:" LL.
       END METHOD TL.
       METHOD-ID. TP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP.
          05 LP1 PIC X(4).
       PROCEDURE DIVISION USING LP.
           DISPLAY "TP:" LP
           MOVE "WXYZ" TO LP.
       END METHOD TP.
       METHOD-ID. TW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LW.
          05 LW1 PIC X(8).
       PROCEDURE DIVISION USING LW.
           DISPLAY "TW:" LW.
       END METHOD TW.
       METHOD-ID. TQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LQ GROUP-USAGE NATIONAL.
          05 LQ1 PIC N(4).
       PROCEDURE DIVISION USING LQ.
           DISPLAY "TQ:" LQ.
       END METHOD TQ.
       METHOD-ID. TG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LG1 PIC X(4).
       PROCEDURE DIVISION USING LG.
           DISPLAY "TG:" LG.
       END METHOD TG.
       METHOD-ID. TX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING LX.
           DISPLAY "TX:" LX.
       END METHOD TX.
       METHOD-ID. TJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LJ PIC X(4) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING LJ.
           DISPLAY "TJ:" LJ
           MOVE "QR" TO LJ.
       END METHOD TJ.
       METHOD-ID. TS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS TYPE ST-T.
       PROCEDURE DIVISION USING LS.
           DISPLAY "TS:" S1 OF LS.
       END METHOD TS.
       METHOD-ID. TR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR.
          05 LR1 PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
           MOVE "RRRR" TO LR1.
       END METHOD TR.
       METHOD-ID. TC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC USAGE OBJECT REFERENCE C5686A.
       PROCEDURE DIVISION RETURNING LC.
           SET LC TO SELF.
       END METHOD TC.
       END OBJECT.
       END CLASS C5686A.
*>--- test
*> id: pb5640-invoke-bit-refmod-data-length
*> rules: [2002-SR-14.8.22.2-12]
*> portable: unverified
*>---
      *> kb/Work PB5640. §2002:14.8.22.2 SR12 (and §2014:14.9.22.2 SR12): the whole reference modification of a bit argument, its leftmost
      *> position and its length, consists of only fixed-point numeric literals or all-literal arithmetic expressions, so B8(1:L) with the
      *> data-name L is refused at 2002 and 2014 (COBOL2453). §2023:14.9.23.3 SR12 narrows the rule to "subscripting and the leftmost
      *> position in a reference modification", so the same program is accepted at 2023 (pb5640-invoke-bit-refmod-data-length-2023). Control: pb5640-invoke-bit-refmod-literal-length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           IF O NOT = NULL
               INVOKE O "TAKEB" USING B8(1:L)
           END-IF.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM PB5640B.
*>--- test
*> id: pb5640-invoke-bit-refmod-literal-length
*> rules: [2002-SR-14.8.22.2-12]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB5640. §2002:14.8.22.2 SR12: "If identifier-3 or identifier-4 references a bit data item, it shall be described such that:
      *> a) subscripting and reference modification in that identifier consist of only fixed-point numeric literals or arithmetic expressions
      *> in which all operands are fixed-point numeric literals and the exponentiation operator is not specified; and b) it is aligned on a byte
      *> boundary." B8(1:8) writes a literal leftmost position AND a literal length and starts on a byte boundary, so the rule is met.
      *> The same argument with a data-name length is pb5640-invoke-bit-refmod-data-length. Why it can fail: the screen refuses the literal
      *> length, or refuses the argument at an edition whose rule it satisfies.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 BG.
          05 B8 PIC 1(16) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           IF O NOT = NULL
               INVOKE O "TAKEB" USING B8(1:8)
           END-IF.
           DISPLAY "COMPILED".
           GOBACK.
       END PROGRAM PB5640A.
