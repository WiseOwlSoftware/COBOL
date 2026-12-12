*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1231_constant_forward_references
*> rules: [SR-13.10.3-2, SR-13.10.3-4, SR-13.10.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1231 - a reference may PRECEDE the constant entry it names (ISO 13.10, 2002). No clause of 13.10
      *> or 8.4 orders them, and 13.10.3 SR4 ("The length of data-name-1 or data-name-2 shall not be dependent,
      *> directly or indirectly, upon the value of constant-name-1") and SR5 (the same for the literals of
      *> literal-1 / arithmetic-expression-1) forbid only a CIRCULAR dependence, which they could not do if every
      *> reference had to follow its entry. Expected values (13.10.4 GR1/GR3/GR4/GR6):
      *>   K  = 7   LENGTH OF W, W described after K;  A is X(K) and precedes both, so A is X(7)
      *>   KB = 4   K2 + 1 with K2 = 3 described later; B is X(KB) = X(4)
      *>   C is X(3)  PIC X(K3) before 01 K3 CONSTANT AS 3 (13.10.3 SR2, repetition)
      *>   T is 2   OCCURS KT TIMES before KT (SR2, an integer constant for integer-1)
      *>   V = 42   VALUE KV before KV (SR2, a literal position)
      *>   KL = 6   LENGTH OF L, L described in the LINKAGE SECTION after this section
      *>   D is X(6)  PIC X(KD), KD = LENGTH OF L: the value is needed before L's section is reached
      *> The negative half: negative/pb1231-constant-direct-cycle, pb1231-constant-indirect-cycle and
      *> pb1231-constant-length-cycle (the circular shapes SR4/SR5 forbid).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1231FWD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(K).
       01 K CONSTANT AS LENGTH OF W.
       01 W PIC X(7).
       01 B PIC X(KB).
       01 KB CONSTANT AS K2 + 1.
       01 K2 CONSTANT AS 3.
       01 C PIC X(K3).
       01 K3 CONSTANT AS 3.
       01 T.
          05 E PIC X OCCURS KT TIMES.
       01 KT CONSTANT AS 2.
       01 V PIC 9(2) VALUE KV.
       01 KV CONSTANT AS 42.
       01 KL CONSTANT AS LENGTH OF L.
       01 D PIC X(KD).
       01 KD CONSTANT AS LENGTH OF L.
       LINKAGE SECTION.
       01 L PIC X(6).
       PROCEDURE DIVISION.
           DISPLAY "K=" K " A=" FUNCTION LENGTH(A) " KB=" KB
               " B=" FUNCTION LENGTH(B) " C=" FUNCTION LENGTH(C)
               " T=" FUNCTION LENGTH(T) " V=" V " KL=" KL
               " D=" FUNCTION LENGTH(D)
           GOBACK.
END PROGRAM PB1231FWD.
*>--- test
*> id: pb1232-constant-length-noninteger-subscript
*> rules: [SR-13.10.3-3]
*> portable: unverified
*>---
      *> 13.10.3 SR3: "All subscripts of data-name-1 and data-name-2 shall be literals" - a subscript is an integer
      *> position, and SR2 admits a constant-name there only as the literal of its own class and category, so the
      *> non-integer constant KD (1.5) is not an integer literal subscript (kb/Work PB1232).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1232NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KD CONSTANT AS 1.5.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 K CONSTANT AS LENGTH OF E (KD).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1232_constant_length_constant_subscript
*> rules: [SR-13.10.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1232 - an INTEGER constant-name as a subscript of the LENGTH OF / BYTE-LENGTH OF operand
      *> (ISO 13.10, 2002). 13.10.3 SR3: "All subscripts of data-name-1 and data-name-2 shall be literals"; SR2:
      *> "constant-name-1 may be used anywhere that a format specifies a literal of the class and category of
      *> constant-name-1", and GR1/GR3 make the reference "as if [the] literal were written" - so KI, an integer
      *> constant, is a literal subscript. A subscript never changes the length (every occurrence shares one
      *> description):
      *>   K1 = 3    E (KI): E is PIC X(3)
      *>   K2 = 4    BYTE-LENGTH OF C OF R (KI 1): C is PIC N(2), 2 bytes per national position
      *>   K3 = 3    E (KJ), KJ = KI + 1 (an expression constant is an integer, GR3/GR4)
      *> The negative half: negative/pb1232-constant-length-noninteger-subscript (a non-integer constant).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1232CSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KI CONSTANT AS 2.
       01 KJ CONSTANT AS KI + 1.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 TT.
          05 R OCCURS 3.
             10 C PIC N(2) OCCURS 2.
       01 K1 CONSTANT AS LENGTH OF E (KI).
       01 K2 CONSTANT AS BYTE-LENGTH OF C OF R (KI 1).
       01 K3 CONSTANT AS LENGTH OF E (KJ).
       PROCEDURE DIVISION.
           DISPLAY "K1=" K1 " K2=" K2 " K3=" K3
           GOBACK.
END PROGRAM PB1232CSUB.
*>--- test
*> id: pb5709-constant-length-data-name-subscript-from-2014
*> rules: [SR-13.10.3-3]
*> portable: unverified
*>---
      *> 13.10.3 SR3: "All subscripts of data-name-1 and data-name-2 shall be literals." (kb/Work PB5709) The
      *> rule first stands in 2014 (13.10.2 SR3); COBOL-2002's constant entry has none, so the same program is
      *> legal there (13.9@2002-CONSTANT-ENTRY/pb5709-constant-length-data-name-subscript). The subscript I is
      *> a data-name, not a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5709NO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 T.
          05 E PIC X(3) OCCURS 4.
       01 K CONSTANT AS LENGTH OF E (I).
       PROCEDURE DIVISION.
           DISPLAY "K=" K
           STOP RUN.
*>--- test
*> id: pb1231-constant-length-cycle
*> rules: [SR-13.10.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1231 - 13.10.3 SR4: "The length of data-name-1 or data-name-2 shall not be dependent, directly
      *> or indirectly, upon the value of constant-name-1". W is described after K, which is legal by itself, but
      *> W's own PICTURE repetition is K, so the length K measures depends on K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1231LCY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS LENGTH OF W.
       01 W PIC X(K).
       PROCEDURE DIVISION.
           DISPLAY K
           STOP RUN.
*>--- test
*> id: pb1941-constant-length-cycle-open-record
*> rules: [SR-13.10.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1941 - 13.10.3 SR4: "The length of data-name-1 or data-name-2 shall not be dependent, directly
      *> or indirectly, upon the value of constant-name-1". A's PICTURE demands K while R is being described, and
      *> K measures W, a later entry of the same record. Measuring a later entry of an open record is legal by
      *> itself (conformance/2002/pb1941_constant_length_inside_open_record), but W's own subordinate is X(K),
      *> so the length K measures depends on K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1941CYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(K).
          05 W.
             10 WA PIC X(K).
       01 K CONSTANT AS LENGTH OF W.
       PROCEDURE DIVISION.
           DISPLAY K
           STOP RUN.
*>--- test
*> id: pb1941_constant_length_inside_open_record
*> rules: [SR-13.10.3-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1941 - a constant's LENGTH OF / BYTE-LENGTH OF operand may stand LATER inside the very record
      *> whose description demands the constant (ISO 13.10, 2002). 13.10.3 SR4 ("The length of data-name-1 or
      *> data-name-2 shall not be dependent, directly or indirectly, upon the value of constant-name-1") forbids
      *> only a circular dependence, and none of these lengths depends on its constant. Expected values
      *> (13.10.4 GR6 "determined as specified in the LENGTH intrinsic function", GR5 the BYTE-LENGTH one):
      *>   K  = 7    LENGTH OF W OF G; W of G is PIC X(7) (the W of H is PIC X(5) and is not the one named)
      *>   KG = 20   LENGTH OF G = W 7 + Z 7 (PIC X(K)) + T 3 x TE 2; G depends on K, never on KG
      *>   KT = 2    BYTE-LENGTH OF TE (2), PIC X(2), one byte per character
      *>   A is X(7), B is X(20), C is X(2): R = 7 + 20 + 20 + 5 + 2 + 3 = 57
      *> The negative half: negative/pb1941-constant-length-cycle-open-record (SR4's circular shape inside an
      *> open record).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1941OPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(K).
          05 B PIC X(KG).
          05 G.
             10 W PIC X(7) VALUE "SEVEN77".
                88 W-SEVEN VALUE "SEVEN77".
             10 Z PIC X(K) VALUE "ZZZZZZZ".
             10 T OCCURS 3.
                15 TE PIC X(2).
          05 H.
             10 W PIC X(5) VALUE "FIVE5".
          05 C PIC X(KT).
          05 F PIC X(3) VALUE "END".
       01 K CONSTANT AS LENGTH OF W OF G.
       01 KG CONSTANT AS LENGTH OF G.
       01 KT CONSTANT AS BYTE-LENGTH OF TE (2).
       PROCEDURE DIVISION.
           DISPLAY "K=" K " KG=" KG " KT=" KT
               " A=" FUNCTION LENGTH(A) " B=" FUNCTION LENGTH(B)
               " C=" FUNCTION LENGTH(C) " R=" FUNCTION LENGTH(R)
           MOVE "X" TO TE (3)
           DISPLAY G "|" W OF H "|" F
           IF W-SEVEN
               DISPLAY "W-SEVEN"
           END-IF
           GOBACK.
END PROGRAM PB1941OPN.
*>--- test
*> id: pb2867-constant-length-composed-cycle
*> rules: [SR-13.10.3-4]
*> portable: unverified
*>---
      *> kb/Work PB2867 - 13.10.3 SR4: "The length of data-name-1 or data-name-2 shall not be dependent, directly
      *> or indirectly, upon the value of constant-name-1". V's OCCURS clause demands K while G is being
      *> described. Measuring a subordinate V's TYPE clause supplies is legal by itself
      *> (pb2867_constant_length_composed_open_entry), but K measures G, the group V is subordinate to, and
      *> G's length is V's occurrence count times T's length - so the length K measures depends on K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2867CYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 M PIC X(3).
       01 G.
          05 V TYPE T OCCURS K.
       01 K CONSTANT AS LENGTH OF G.
       PROCEDURE DIVISION.
           DISPLAY K
           STOP RUN.
*>--- test
*> id: pb2867_constant_length_composed_open_entry
*> rules: [SR-13.10.3-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2867 - a constant's LENGTH OF / BYTE-LENGTH OF operand may be a subordinate that the TYPE or
      *> SAME AS clause of the very entry whose OCCURS clause demands the constant supplies (ISO 13.10, 2002).
      *> 13.18.57.4 GR1: "The effect of the TYPE clause is as though the data description identified by
      *> type-name-1 had been coded in place of the TYPE clause" (13.18.49.4 GR1 says the same of SAME AS), so
      *> 05 V TYPE T OCCURS K is 05 V OCCURS K with T's subordinates under it, and 13.10.3 SR4 ("The length of
      *> data-name-1 or data-name-2 shall not be dependent, directly or indirectly, upon the value of
      *> constant-name-1") is not violated: an element's subordinate does not depend on the occurrence count.
      *> Each operand is a table element, subscripted by literals (8.4.2.3.3 SR5, 13.10.3 SR3). Expected values
      *> (13.10.4 GR6 the LENGTH value, GR5 the BYTE-LENGTH value):
      *>   K  = 3   LENGTH OF M OF V (1), T's M PIC X(3) - so V OCCURS 3 TIMES
      *>   KB = 2   BYTE-LENGTH OF N OF W (1), T's N PIC 9(4) COMP-5 - so W OCCURS 2 TIMES
      *>   KU = 5   LENGTH OF Q OF S (1), P's Q PIC X(5) under S SAME AS P - so S OCCURS 5 TIMES
      *>   G = V 3 x (3 + 2) + W 2 x (3 + 2) + S 5 x 5 = 15 + 10 + 25 = 50 bytes
      *> The negative half: pb2867-constant-length-composed-cycle (SR4's circular shape through a TYPE clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2867CMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 M PIC X(3).
          05 N PIC 9(4) COMP-5.
       01 P.
          05 Q PIC X(5).
       01 G.
          05 V TYPE T OCCURS K.
          05 W TYPE T OCCURS KB.
          05 S SAME AS P OCCURS KU.
       01 K CONSTANT AS LENGTH OF M OF V (1).
       01 KB CONSTANT AS BYTE-LENGTH OF N OF W (1).
       01 KU CONSTANT AS LENGTH OF Q OF S (1).
       PROCEDURE DIVISION.
           DISPLAY K " " KB " " KU
           DISPLAY FUNCTION BYTE-LENGTH(G)
           MOVE "ABC" TO M OF V (3)
           DISPLAY M OF V (3)
           GOBACK.
END PROGRAM PB2867CMP.
*>--- test
*> id: pb1231-constant-direct-cycle
*> rules: [SR-13.10.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1231 - 13.10.3 SR5: "Neither the value of literal-1 nor the value of any of the literals in
      *> arithmetic-expression-1 shall be dependent, directly or indirectly, upon the value of constant-name-1".
      *> J's expression names J itself: the DIRECT dependence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1231DCY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J CONSTANT AS J + 1.
       PROCEDURE DIVISION.
           DISPLAY J
           STOP RUN.
*>--- test
*> id: pb1231-constant-indirect-cycle
*> rules: [SR-13.10.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1231 - 13.10.3 SR5: "Neither the value of literal-1 nor the value of any of the literals in
      *> arithmetic-expression-1 shall be dependent, directly or indirectly, upon the value of constant-name-1".
      *> K names K2, which names K: the INDIRECT dependence. Each reference alone is legal - K2 is written after
      *> K - so only the cycle is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1231ICY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS K2 + 1.
       01 K2 CONSTANT AS K * 2.
       PROCEDURE DIVISION.
           DISPLAY K
           STOP RUN.
*>--- test
*> id: constant-figurative
*> rules: [SR-13.10.3-6]
*> portable: unverified
*>---
*> ISO 1989:2023 13.10.3 SR6 - literal-1 of a constant entry shall not be a figurative constant
*> (COBOL1547).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC05.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS SPACE.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
