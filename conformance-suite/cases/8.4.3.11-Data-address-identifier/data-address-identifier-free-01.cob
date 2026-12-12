*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1042_cell_variable_components
*> rules: [GR-8.4.3.11.4-1, SR-8.5.1.9.1-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1042 — variable-length components of a CELL-BACKED record: an ADDRESS-OF-taken
      *> record holding a dynamic-capacity table, a dynamic-length item in each occurrence of a
      *> fixed table of an EXTERNAL record, and a dynamic-capacity table nested in another's element.
      *> ISO/IEC 1989:2023 §2023:8.4.3.11.4 GR1: ADDRESS OF DT "contains the address of identifier-1",
      *> and §2023:8.5.1.9.1 SR3 lets DT hold the table ("may be nested in any combination to the same
      *> number of levels as a fixed-capacity table"). §2023:8.5.1.9.5: an occurrence a statement
      *> creates is INITIALIZEd TO VALUE (the INITIALIZED phrase). §2023:8.5.1.12.1: every occurrence
      *> of E holds its own dynamic-length item, truncated at its LIMIT (§2023:8.5.1.10.4), and
      *> FUNCTION LENGTH counts each at its current length (§2023:15.50.4 RV7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1042CV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 DT.
          05 DH PIC X(2) VALUE "HD".
          05 DX OCCURS DYNAMIC CAPACITY IN DC FROM 2 INITIALIZED.
             10 DY PIC X(2) VALUE "YY".
             10 DN PIC 9(2) VALUE 7.
       01 B BASED.
          05 BH PIC X(2).
       01 PB1042XE EXTERNAL.
          05 E OCCURS 3.
             10 EF PIC X.
             10 ED PIC X DYNAMIC LENGTH LIMIT 5.
       01 PB1042XN EXTERNAL.
          05 NO1 OCCURS DYNAMIC CAPACITY IN NC1.
             10 NI OCCURS DYNAMIC CAPACITY IN NC2.
                15 NV PIC X(2).
             10 NL PIC X DYNAMIC LENGTH LIMIT 4.
       01 I PIC 9(4).
       01 K PIC 9(4).
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF DT
           SET ADDRESS OF B TO P
           DISPLAY "1 " DC " [" DT "] " BH
           MOVE "ZZ" TO DY(4)
           DISPLAY "2 " DC " [" DT "]"
           SET DC UP BY 1
           DISPLAY "3 " DC " [" DT "]"
           MOVE 0 TO K
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > DC
              ADD DN(I) TO K
           END-PERFORM
           DISPLAY "4 " K " " FUNCTION LENGTH(DT)
           INITIALIZE DT
           DISPLAY "5 " DC " [" DT "]"
           MOVE "a" TO EF(1) EF(2) EF(3)
           MOVE "BC" TO ED(2)
           MOVE "DEFGHIJ" TO ED(3)
           DISPLAY "6 [" PB1042XE "] [" ED(2) "] [" ED(3) "] "
                   FUNCTION LENGTH(E(3)) " " FUNCTION LENGTH(PB1042XE)
           MOVE "PQ" TO NV(2, 3)
           MOVE "LMN" TO NL(2)
           DISPLAY "7 " NC1 " [" NV(2, 3) "] [" NL(2) "] [" NO1(2) "]"
           GOBACK.
END PROGRAM PB1042CV.
*>--- test
*> id: pb1408-call-address-of-restricted-pointer-into-target-formal
*> rules: [GR-8.4.3.11.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1408. ISO 14.8.2.3.2 (class pointer): "if either is a restricted pointer, both shall be restricted
      *> and of the same type". ADDRESS OF RP is, by 8.4.3.11.4 GR2, restricted to the type of RP -- PT -- and the
      *> formal FR is restricted to T-REC, the type RP's value addresses, so the argument does not conform: refused
      *> COBOL1688 (the CALL arm of the one AddressOfRestriction accessor the SET arm shares). The conforming
      *> spellings are the positive golden 2002/pb1408_address_of_restricted_pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1408N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 RP TYPE PT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "ONREC" AS NESTED USING BY CONTENT ADDRESS OF RP
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ONREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       LINKAGE SECTION.
       01 FR TYPE PT.
       PROCEDURE DIVISION USING FR.
           GOBACK.
       END PROGRAM ONREC.
       END PROGRAM PB1408N3.
*>--- test
*> id: pb1408-set-address-of-based-from-restricted-pointer-address
*> rules: [GR-8.4.3.11.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1408. ISO 8.4.3.11.4 GR2: "If identifier-1 is a strongly-typed group item or a restricted
      *> data-pointer, the data-address-identifier is a restricted data-pointer that is restricted to the type of
      *> identifier-1." RP is a restricted data-pointer declared TYPE PT, so it is of type PT and ADDRESS OF RP is
      *> restricted to PT -- never to T-REC, the type of the item RP's value addresses. 14.9.39.3 SR19: "If data-name-1
      *> is a strongly-typed group item ..., identifier-6 shall reference a data-pointer restricted to the type of
      *> data-name-1." BS is a strongly-typed group of type T-REC, so a pointer cell (ADDRESS OF RP, restricted to PT)
      *> shall not become the address of BS: refused COBOL0869. The conforming spellings are the positive golden
      *> 2002/pb1408_address_of_restricted_pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1408N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
          05 T-G.
             10 T-A PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 RP TYPE PT.
       01 BS TYPE T-REC BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET ADDRESS OF BS TO ADDRESS OF RP
           STOP RUN.
*>--- test
*> id: pb1408-set-address-of-based-from-subordinate-strong-group
*> rules: [GR-8.4.3.11.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1408. ISO 8.4.3.11.4 GR2 over a strongly-typed group NESTED in a strong record: T-G is a group
      *> subordinate to the type declaration T-REC (Annex D.8.3: strongly-typed group items "are subordinate to a type
      *> declaration with the STRONG phrase"), so ADDRESS OF T-G OF S is a restricted data-pointer restricted to "the
      *> type of identifier-1", and by 8.5.3.1's second alternative the type of a subordinate item is the declaration
      *> PLUS its relative position and length in it, which T-REC itself (whole record) does not have. 14.9.39.3 SR19:
      *> "If data-name-1 is a strongly-typed group item ..., identifier-6 shall reference a data-pointer restricted
      *> to the type of data-name-1." BS is of type T-REC, so the address of the subordinate group shall not become
      *> the address of BS (it used to compile and abort at run time with EC-BOUND-PTR): refused COBOL0869.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1408N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
          05 T-G.
             10 T-A PIC X(4).
       01 S TYPE T-REC.
       01 BS TYPE T-REC BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET ADDRESS OF BS TO ADDRESS OF T-G OF S
           STOP RUN.
*>--- test
*> id: pb1408_address_of_restricted_pointer
*> rules: [GR-8.4.3.11.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1408 -- the TYPE OF identifier-1 in ADDRESS OF identifier-1.
      *> 8.4.3.11.4 GR2: "If identifier-1 is a strongly-typed group item or a
      *> restricted data-pointer, the data-address-identifier is a restricted
      *> data-pointer that is restricted to the type of identifier-1."
      *> RP is a restricted data-pointer declared TYPE PT (13.18.60.3 SR18
      *> admits the restriction only in a type declaration), so it is a typed
      *> item of type PT: ADDRESS OF RP is restricted to PT -- not to T-REC,
      *> the type of the item RP's VALUE addresses.
      *> 14.9.39.3 SR19, first sentence: PP is restricted to PT, so
      *> identifier-6 (ADDRESS OF RP) shall be restricted to the same type:
      *> legal.  Second/last sentence: BP is a based item TYPE PT, so a pointer
      *> restricted to PT may address it.  The inner address (RP, restricted to
      *> T-REC through ADDRESS OF S, a strongly-typed group) reaches BS.
      *> 14.8.2.3.2: "if either is a restricted pointer, both shall be
      *> restricted and of the same type" -- ADDRESS OF RP into a formal
      *> restricted to PT, and ADDRESS OF S into one restricted to T-REC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1408OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
          05 T-G.
             10 T-A PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 PPT IS TYPEDEF USAGE POINTER TO PT.
       01 S TYPE T-REC.
       01 RP TYPE PT.
       01 PP TYPE PPT.
       01 BP TYPE PT BASED.
       01 BS TYPE T-REC BASED.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AB" TO T-X OF S
           MOVE "WXYZ" TO T-A OF T-G OF S
           SET RP TO ADDRESS OF S
           SET PP TO ADDRESS OF RP
           SET ADDRESS OF BP TO PP
           SET ADDRESS OF BS TO BP
           DISPLAY "X=" T-X OF BS " A=" T-A OF T-G OF BS
           CALL "ONPT" AS NESTED USING BY CONTENT ADDRESS OF RP
           CALL "ONREC" AS NESTED USING BY CONTENT ADDRESS OF S
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ONPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
          05 T-G.
             10 T-A PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       01 PPT IS TYPEDEF USAGE POINTER TO PT.
       LINKAGE SECTION.
       01 F TYPE PPT.
       PROCEDURE DIVISION USING F.
           DISPLAY "ONPT"
           GOBACK.
       END PROGRAM ONPT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ONREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-X PIC X(2).
          05 T-G.
             10 T-A PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO T-REC.
       LINKAGE SECTION.
       01 FR TYPE PT.
       PROCEDURE DIVISION USING FR.
           DISPLAY "ONREC"
           GOBACK.
       END PROGRAM ONREC.
       END PROGRAM PB1408OK.
*>--- test
*> id: pb1019_address_of_linkage_formal
*> rules: [SR-8.4.3.11.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1019 -- ADDRESS OF a program's own LINKAGE formal.
      *> ISO 8.4.3.11.3 SR1: identifier-1 "shall reference a data item
      *> defined in the file section, working-storage section,
      *> local-storage section, or linkage section"; 8.4.3.11.4 GR1: the
      *> result "contains the address of identifier-1".  A formal passed
      *> BY REFERENCE operates "as if the formal parameter occupies the
      *> same storage area as the argument" (14.2.3 GR8), so a store
      *> through a BASED item addressed at the formal reaches the caller's
      *> argument; a BY CONTENT argument's copy absorbs it (14.2.3 GR9).
      *> The third leg: a GLOBAL formal addressed from a contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1019M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       01 N PIC 9(3) VALUE 12.
       01 V PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
           CALL "PB1019C" USING A N BY CONTENT V
           DISPLAY "M A=" A " N=" N " V=" V
           GOBACK.
       END PROGRAM PB1019M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1019C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 AB PIC X(4) BASED.
       01 NB PIC 9(3) BASED.
       01 VB PIC 9(2) BASED.
       LINKAGE SECTION.
       01 L PIC X(4) GLOBAL.
       01 LN PIC 9(3).
       01 LV PIC 9(2).
       PROCEDURE DIVISION USING L LN LV.
           SET P TO ADDRESS OF L
           SET ADDRESS OF AB TO P
           DISPLAY "C AB=" AB
           SET ADDRESS OF NB TO ADDRESS OF LN
           ADD 100 TO NB
           SET ADDRESS OF VB TO ADDRESS OF LV
           ADD 1 TO VB
           DISPLAY "C LN=" LN " LV=" LV
           CALL "PB1019N"
           DISPLAY "C L=" L
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1019N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XB PIC X(4) BASED.
       PROCEDURE DIVISION.
           SET ADDRESS OF XB TO ADDRESS OF L
           DISPLAY "N XB=" XB
           MOVE "WXYZ" TO XB
           GOBACK.
       END PROGRAM PB1019N.
       END PROGRAM PB1019C.
*>--- test
*> id: pb1062-address-of-object-data
*> rules: [SR-8.4.3.11.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1062. ISO 8.4.3.11.3 SR1, second sentence: "Identifier-1 shall not be defined in the working-storage or
      *> file section of an object or a factory object." Each ADDRESS OF below names an item of the OBJECT's (OW) or the
      *> FACTORY's (FW) working storage, in the three surfaces the one operand screen serves: the SET sender, the
      *> relation operand and the CALL argument. All are refused COBOL2784. A method's own LOCAL-STORAGE (LP, LM) is
      *> legal and is addressed in the same statements.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1062N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FW PIC X(4) VALUE "FACT".
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LP USAGE POINTER.
       01 LM PIC X(4).
       PROCEDURE DIVISION.
           SET LP TO ADDRESS OF LM
           SET LP TO ADDRESS OF FW.
       END METHOD FM.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OW PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LP USAGE POINTER.
       01 LM PIC X(4).
       PROCEDURE DIVISION.
           SET LP TO ADDRESS OF LM
           SET LP TO ADDRESS OF OW
           IF LP = ADDRESS OF OW
               DISPLAY "EQ"
           END-IF
           CALL "SINK" USING BY CONTENT ADDRESS OF OW.
       END METHOD M.
       END OBJECT.
       END CLASS PB1062N.
*>--- test
*> id: pb1407-address-of-object-reference-and-strong-leaf
*> rules: [SR-8.4.3.11.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1407. ISO 8.4.3.11.3 SR2: "Identifier-1 shall not reference an object reference or an elementary item
      *> subordinate to a strongly-typed group item." Both halves are refused COBOL2785 (the SR2 text names the rule),
      *> in the SET sender and the relation operand. The legal neighbours compile: the address of the strongly-typed
      *> GROUP itself (a restricted data-pointer, 8.4.3.11.4 GR2) and of a leaf of a WEAKLY typed record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1407N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 T-REC IS TYPEDEF STRONG.
          05 T-A PIC X(4).
       01 W-REC IS TYPEDEF.
          05 W-A PIC X(4).
       01 S TYPE T-REC.
       01 WK TYPE W-REC.
       01 P USAGE POINTER.
       01 T-RP IS TYPEDEF USAGE POINTER TO T-REC.
       01 PS TYPE T-RP.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF O
           SET P TO ADDRESS OF T-A OF S
           IF P = ADDRESS OF T-A OF S
               DISPLAY "EQ"
           END-IF
           SET PS TO ADDRESS OF S
           SET P TO ADDRESS OF W-A OF WK
           STOP RUN.
*>--- test
*> id: pb665_restricted_pointer_conforming
*> rules: [SR-8.4.3.11.3-2, SR-14.9.39.3-19, SR-14.9.39.3-24]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB665 + PB816 -- the CONFORMING spellings of the two
      *> restricted-data-pointer rules their negatives refuse.
      *> 14.9.39.3 SR19, last sentence: "If identifier-6 references a
      *> restricted data-pointer, either identifier-5 shall reference a
      *> data-pointer restricted to the same type or data-name-1 shall
      *> be a typed item of the type to which identifier-6 is
      *> restricted."  SET ADDRESS OF has no identifier-5, so the based
      *> receiver R2, declared TYPE T-REC, is that typed item, and the
      *> storage is read through the type it was written with.
      *> SR24: "Identifier-9 shall not be a data-pointer restricted to a
      *> type described with the STRONG phrase" -- so pointer arithmetic
      *> is legal over an UNRESTRICTED pointer and over a pointer
      *> restricted to a type described WITHOUT it (W-REC below).
      *> 8.4.3.11.4 GR2 makes ADDRESS OF a strongly-typed group item a
      *> restricted data-pointer; the address of a leaf of a WEAKLY typed
      *> record is unrestricted (8.4.3.11.3 SR2 bars only a leaf of a
      *> STRONGLY typed group).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB665OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 T-A PIC X(4).
          05 T-B PIC X(4).
       01 T-RP IS TYPEDEF USAGE POINTER TO T-REC.
       01 W-REC IS TYPEDEF.
          05 W-A PIC X(4).
          05 W-B PIC X(4).
       01 W-RP IS TYPEDEF USAGE POINTER TO W-REC.
       01 HOLDER TYPE T-REC.
       01 R2 TYPE T-REC BASED.
       01 PS TYPE T-RP.
       01 PQ TYPE T-RP.
       01 WBASE TYPE W-REC BASED.
       01 PW TYPE W-RP.
       01 WH TYPE W-REC.
       01 PU USAGE POINTER.
       01 UB PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCD" TO T-A OF HOLDER
           MOVE "WXYZ" TO T-B OF HOLDER
           SET PS TO ADDRESS OF HOLDER
           SET ADDRESS OF R2 TO PS
           DISPLAY "R2=" T-A OF R2 T-B OF R2
           SET PQ TO PS
           SET ADDRESS OF R2 TO PQ
           DISPLAY "COPY=" T-B OF R2
           ALLOCATE WBASE RETURNING PW
           MOVE "WEAK" TO W-A OF WBASE
           SET PW UP BY 4
           SET PW DOWN BY 4
           SET ADDRESS OF WBASE TO PW
           DISPLAY "WEAK=" W-A OF WBASE
           MOVE "LEFT" TO W-A OF WH
           MOVE "RGHT" TO W-B OF WH
           SET PU TO ADDRESS OF W-A OF WH
           SET PU UP BY 4
           SET ADDRESS OF UB TO PU
           DISPLAY "LEAF=" UB
           GOBACK.
END PROGRAM PB665OK.
*>--- test
*> id: pb1407-address-of-constant-record
*> rules: [SR-8.4.3.11.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1407. ISO 8.4.3.11.3 SR3: "Identifier-1 shall not reference a data item that is described with the
      *> CONSTANT RECORD clause, or any data item subordinate to such a data item." A pointer to a constant record would
      *> let a BASED view write the constant, so the record (CR) and its subordinate (CR-A) are each refused COBOL2785,
      *> in the SET sender and the relation operand. An ordinary record (OR1) is addressed in the same statement shapes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1407N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CR-A PIC X(4) VALUE "ABCD".
       01 OR1.
          05 OR-A PIC X(4) VALUE "WXYZ".
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF CR
           SET P TO ADDRESS OF CR-A
           IF P = ADDRESS OF CR-A
               DISPLAY "EQ"
           END-IF
           SET P TO ADDRESS OF OR1
           SET P TO ADDRESS OF OR-A
           STOP RUN.
*>--- test
*> id: pb1407-address-of-bit-alignment
*> rules: [SR-8.4.3.11.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1407. ISO 8.4.3.11.3 SR4: "If identifier-1 is a bit data item, identifier-1 shall be described such
      *> that: a) subscripting and reference modification in identifier-1 consist of only fixed-point numeric literals or
      *> arithmetic expressions in which all operands are fixed-point numeric literals and the exponentiation operator is
      *> not specified; and b) it is aligned on a byte boundary." Each ADDRESS OF below breaks one half and is refused
      *> COBOL2786: B2 starts at bit 3 of its record (b); BX(I) subscripts with a data-name, BX(2 ** 1) with an
      *> exponentiation and BX(1)(N:2) positions the slice with a data-name (a). BX(2) and B1 are legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1407N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BR.
          05 B1 PIC 1(3) USAGE BIT.
          05 B2 PIC 1(5) USAGE BIT.
       01 BT.
          05 BX PIC 1(8) USAGE BIT OCCURS 3.
       01 I PIC 9 VALUE 1.
       01 N PIC 9 VALUE 1.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF B1
           SET P TO ADDRESS OF B2
           SET P TO ADDRESS OF BX(2)
           SET P TO ADDRESS OF BX(I)
           SET P TO ADDRESS OF BX(2 ** 1)
           SET P TO ADDRESS OF BX(1)(N:2)
           STOP RUN.
*>--- test
*> id: pb5640-address-of-bit-refmod-data-length
*> rules: [SR-8.4.3.11.3-4]
*> portable: unverified
*>---
      *> kb/Work PB5640. §2023:8.4.3.11.3 SR4a: "subscripting and reference modification in identifier-1 consist of only fixed-point numeric
      *> literals or arithmetic expressions in which all operands are fixed-point numeric literals and the exponentiation operator is not
      *> specified" — the leftmost position AND the length (§2014:8.4.2.11.2 SR4, §2002:8.4.2.11.2 SR3 say the same). Unlike CALL and INVOKE
      *> at 2023, ADDRESS OF does not narrow the rule to the leftmost position, so BX(1:N) is refused at every edition (COBOL2786); BX(1:8)
      *> is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5640C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BX PIC 1(16) USAGE BIT.
       01 N PIC 9 VALUE 8.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF BX(1:8)
           SET P TO ADDRESS OF BX(1:N)
           STOP RUN.
