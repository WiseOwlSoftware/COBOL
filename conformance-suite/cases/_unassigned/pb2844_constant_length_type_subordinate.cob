*>--- conformance-case
*> id: pb2844_constant_length_type_subordinate
*> rules: []
*> accept: [2002]
*> requires: [2002-B.3-3]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB2844 - a constant's LENGTH OF operand may name a subordinate that a TYPE clause supplies
      *> (§2002:13.16.55.3 GR2a: "the subject of the entry is a group whose subordinate elements have the same
      *> names, descriptions, and hierarchy as the subordinate elements of type-name-1"), whether the subject is
      *> described before the constant, after it, or later inside the very record whose description demands the
      *> constant. Each value is the LENGTH function's (§2002:13.9.3 GR6), the length in alphanumeric character
      *> positions (§2002:15.39.3 RV3), so a BINARY leaf in T does not enter any of them. Every value is moved to
      *> an unsigned DISPLAY item before it is displayed. Expected:
      *>   K1 = 5   LENGTH OF M OF V; T's M is PIC X(5)
      *>   K3 = 5   LENGTH OF M OF I OF W OF R, through the nested TYPE T2 (I TYPE T)
      *>   KL = 5   LENGTH OF M OF VL, VL described after the constant
      *>   KO = 5   LENGTH OF M OF VO, VO later inside the open record RO whose A demands KO
      *>   X is X(5) (demands K1), XL is X(5) (demands KL before VL)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2844TYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 M PIC X(5).
          05 N PIC 9(4) BINARY.
       01 T2 TYPEDEF.
          05 H PIC X(2).
          05 I TYPE T.
       01 KL CONSTANT AS LENGTH OF M OF VL.
       01 XL PIC X(KL).
       01 V TYPE T.
       01 R.
          05 Q PIC X.
          05 W TYPE T2.
       01 K1 CONSTANT AS LENGTH OF M OF V.
       01 K3 CONSTANT AS LENGTH OF M OF I OF W OF R.
       01 X PIC X(K1).
       01 RO.
          05 A PIC X(KO).
          05 VO TYPE T.
       01 KO CONSTANT AS LENGTH OF M OF VO.
       01 VL TYPE T.
       01 D1 PIC 9(2).
       01 D2 PIC 9(2).
       01  D1-E PIC Z9.
       01  D2-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE K1 TO D1
           MOVE K3 TO D2
           MOVE D1 TO D1-E
           MOVE D2 TO D2-E
           DISPLAY D1-E " " D2-E
           MOVE KL TO D1
           MOVE KO TO D2
           MOVE D1 TO D1-E
           MOVE D2 TO D2-E
           DISPLAY D1-E " " D2-E
           MOVE FUNCTION LENGTH(X) TO D1
           MOVE FUNCTION LENGTH(XL) TO D2
           MOVE D1 TO D1-E
           MOVE D2 TO D2-E
           DISPLAY D1-E " " D2-E
           STOP RUN.
