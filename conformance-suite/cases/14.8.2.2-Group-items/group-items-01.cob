      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5335_alias_group_argument_length
      *> rules: [SR-14.8.2.2-1, GR-13.18.45.4-1]
      *> accept: [2002, 2014, 2023]
      *> main: yes
      *>---
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
      *> 13.18.45.4 GR1: "When the THROUGH phrase is not specified, all
      *> of the data attributes of data-name-2 become the data
      *> attributes of data-name-1", so GT-ALIAS is the group GT, six
      *> bytes long. A CALL by data-name locates its program at run
      *> time, where 14.9.4.4 GR3d applies the conformance rules of
      *> 14.8.2: by 14.8.2.2 SR1 a group passed by reference "shall be
      *> described with the same number or a smaller number of bytes"
      *> in the formal, so PB5335S6 (six bytes) takes GT-ALIAS and
      *> PB5335S8 (eight) raises EC-PROGRAM-ARG-MISMATCH for it exactly
      *> as for GT (kb/Work PB5335: the alias stated no length, so the
      *> mismatch went undetected and the formal was laid over eight
      *> bytes of a six-byte argument). Each EC= line fails if the
      *> mismatch is not raised (a T= line instead); each T= line
      *> fails if the alias were refused or passed short.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5335M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SIX PIC X(8) VALUE "PB5335S6".
       01 WS-EIGHT PIC X(8) VALUE "PB5335S8".
       01 EX PIC X(31).
       01 REC.
          05 GT.
             10 T PIC X(2) OCCURS 3 TIMES.
       66 GT-ALIAS RENAMES GT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-MISMATCH.
       ERR-PARA.
           MOVE FUNCTION EXCEPTION-STATUS TO EX
           DISPLAY "EC=" EX
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P0.
           MOVE "AABBCC" TO GT
           CALL WS-SIX USING GT
           CALL WS-SIX USING GT-ALIAS
           CALL WS-EIGHT USING GT
           CALL WS-EIGHT USING GT-ALIAS
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PB5335M.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5335S6.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L6.
          05 L PIC X(3) OCCURS 2 TIMES.
       PROCEDURE DIVISION USING L6.
       S0.
           DISPLAY "T=" L6
           GOBACK.
       END PROGRAM PB5335S6.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5335S8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L8.
          05 L PIC X(4) OCCURS 2 TIMES.
       PROCEDURE DIVISION USING L8.
       S0.
           DISPLAY "T=" L8
           GOBACK.
       END PROGRAM PB5335S8.
      *>--- test
      *> id: pb6071_group_actual_by_content
      *> rules: [SR-14.8.2.2-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6071 - an INVOKE argument that is a GROUP passed BY
      *> CONTENT to an ELEMENTARY formal. §2023:14.8.2.2 SR2: "If the
      *> argument is passed by content, the conformance rules are the
      *> same as for a MOVE statement with the argument as the sending
      *> operand and the corresponding formal parameter as the receiving
      *> operand" (§2002:14.7.1.1 is the same words). §2023:14.9.25.4
      *> GR4: a move that is not an elementary move is "treated exactly
      *> as if it were an alphanumeric to alphanumeric elementary move"
      *> (left-justified, space-filled on the right; no numeric
      *> conversion), so each leg shows what the MOVE beside it shows.
      *>   MOVE G  TO X8 : "ABCD    "   INVOKE TX8 BY CONTENT G
      *>   MOVE GN TO N8 : "1234    "   INVOKE TN8 BY CONTENT GN
      *>   MOVE GN TO X4 : "1234"       INVOKE TX  BY CONTENT GN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6071M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C6071.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C6071.
       01 G.
          05 G1 PIC X(2) VALUE "AB".
          05 G2 PIC X(2) VALUE "CD".
       01 GN.
          05 GN1 PIC 9(2) VALUE 12.
          05 GN2 PIC 9(2) VALUE 34.
       01 X8 PIC X(8).
       01 N8 PIC 9(8).
       01 X4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE G TO X8.
           DISPLAY "MOVE X8:" X8 ".".
           MOVE GN TO N8.
           DISPLAY "MOVE N8:" N8 ".".
           MOVE GN TO X4.
           DISPLAY "MOVE X4:" X4 ".".
           INVOKE C6071 "NEW" RETURNING O.
           INVOKE O "TX8" USING BY CONTENT G.
           INVOKE O "TN8" USING BY CONTENT GN.
           INVOKE O "TX" USING BY CONTENT GN.
           GOBACK.
       END PROGRAM PB6071M.

       IDENTIFICATION DIVISION.
       CLASS-ID. C6071 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING LX.
           DISPLAY "INVOKE X4:" LX ".".
       END METHOD TX.
       METHOD-ID. TX8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(8).
       PROCEDURE DIVISION USING LX.
           DISPLAY "INVOKE X8:" LX ".".
       END METHOD TX8.
       METHOD-ID. TN8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(8).
       PROCEDURE DIVISION USING LN.
           DISPLAY "INVOKE N8:" LN ".".
       END METHOD TN8.
       END OBJECT.
       END CLASS C6071.
      *>--- test
      *> id: pb3139_strong_vlg_objref_invoke
      *> rules: [SR-14.8.2.2-2, GR-14.9.25.4-9]
      *> accept: [2014, 2023]
      *>---
      *> kb/Work PB3139 - a STRONGLY-TYPED VARIABLE-LENGTH group whose
      *> members include OBJECT REFERENCE leaves (one in a
      *> dynamic-capacity table's element) crosses an INVOKE BY
      *> REFERENCE, BY CONTENT and as a RETURNING item.
      *> cite.py --check 14.8.2.2 "If either the formal parameter or the
      *>   corresponding argument is a strongly-typed group item, both
      *>   shall be of the same type" -> OK 14.8.2.2 2)
      *> cite.py --check 13.18.60.3 "subordinate to a type declaration
      *>   that includes the STRONG phrase" -> OK 13.18.60.3 14)
      *> cite.py --check 14.2.3 "allocated by the activating runtime
      *>   element" -> OK 14.2.3 9)
      *> cite.py --check 14.6.9.2 "The operation recreates or overwrites
      *>   the receiving table with a copy of the sending table" -> OK
      *> G, H and LG/RG are all TYPE T, and the program's T and the
      *> class's T are equivalent type declarations (8.5.3.1), so every
      *> pairing conforms; before the fix the shape had no crossing
      *> form.
      *> DERIVATION (G: TX "ABC", TD "abc", TN (2) 42, TA -> O, two
      *> occurrences of TT: "aa", and "bb" whose TT-O -> O):
      *>   (1) BY REFERENCE: TAKEG sees LX=ABC N2=042 D=[abc] C=2 X2=bb
      *>       and a set TA and TT-O (2); its MOVEs (TX XYZ, TN (1) 7,
      *>       TD "longer") and its reference to TT-X (3) "cc" (a third
      *>       occurrence, 8.5.1.9.3) are G's:
      *>       REF:XYZ N1=007 D=[longer] C=3 X3=cc.
      *>   (2) BY CONTENT: TAKEG sees LX=DEF N2=042 D=[longer] C=3
      *>       X2=bb; its stores reach only its copy (14.2.3 GR9), so G
      *>       keeps TX DEF and TD "longer": CON:DEF D=[longer] C=3.
      *>   (3) RETURNING (14.8.3.2, same type): MAKEG returns TX RET, TD
      *>       "rd", one occurrence "rr" whose TT-O is SELF, the very
      *>       object O references: RET:RET D=[rd] C=1 X1=rr, SAMEOBJ.
      *> OO, strong types: COBOL 2002; dynamic-length items and
      *> dynamic-capacity tables: COBOL 2014.
       IDENTIFICATION DIVISION.
       CLASS-ID. P3139K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA USAGE OBJECT REFERENCE.
          05 TX PIC X(3).
          05 TD PIC X DYNAMIC LENGTH LIMIT IS 8.
          05 TN PIC 9(3) OCCURS 2.
          05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 4.
             10 TT-O USAGE OBJECT REFERENCE.
             10 TT-X PIC X(2).
       PROCEDURE DIVISION.
       METHOD-ID. TAKEG.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 K PIC Z.
       01 D PIC X(3).
       LINKAGE SECTION.
       01 LG TYPE T.
       PROCEDURE DIVISION USING LG.
           MOVE TC OF LG TO K
           MOVE TN OF LG (2) TO D
           DISPLAY "LX=" TX OF LG " N2=" D
               " D=[" TD OF LG "] C=" K " X2=" TT-X OF LG (2)
           IF TA OF LG = NULL OR TT-O OF LG (2) = NULL
               DISPLAY "TA:NULL"
           ELSE
               DISPLAY "TA:SET"
           END-IF
           MOVE "XYZ" TO TX OF LG
           MOVE 7 TO TN OF LG (1)
           MOVE "longer" TO TD OF LG
           MOVE "cc" TO TT-X OF LG (3)
           GOBACK.
       END METHOD TAKEG.
       METHOD-ID. MAKEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RG TYPE T.
       PROCEDURE DIVISION RETURNING RG.
           MOVE "RET" TO TX OF RG
           MOVE "rd" TO TD OF RG
           MOVE "rr" TO TT-X OF RG (1)
           SET TT-O OF RG (1) TO SELF
           GOBACK.
       END METHOD MAKEG.
       END OBJECT.
       END CLASS P3139K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3139M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P3139K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA USAGE OBJECT REFERENCE.
          05 TX PIC X(3).
          05 TD PIC X DYNAMIC LENGTH LIMIT IS 8.
          05 TN PIC 9(3) OCCURS 2.
          05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 4.
             10 TT-O USAGE OBJECT REFERENCE.
             10 TT-X PIC X(2).
       01 G TYPE T.
       01 H TYPE T.
       01 O USAGE OBJECT REFERENCE P3139K.
       01 K PIC Z.
       01 D PIC X(3).
       PROCEDURE DIVISION.
           INVOKE P3139K "NEW" RETURNING O
           MOVE "ABC" TO TX OF G
           MOVE "abc" TO TD OF G
           MOVE 42 TO TN OF G (2)
           SET TA OF G TO O
           MOVE "aa" TO TT-X OF G (1)
           MOVE "bb" TO TT-X OF G (2)
           SET TT-O OF G (2) TO O
           INVOKE O "TAKEG" USING G
           MOVE TC OF G TO K
           MOVE TN OF G (1) TO D
           DISPLAY "REF:" TX OF G " N1=" D
               " D=[" TD OF G "] C=" K " X3=" TT-X OF G (3)
           MOVE "DEF" TO TX OF G
           INVOKE O "TAKEG" USING BY CONTENT G
           MOVE TC OF G TO K
           DISPLAY "CON:" TX OF G " D=[" TD OF G "] C=" K
           INVOKE O "MAKEG" RETURNING H
           MOVE TC OF H TO K
           DISPLAY "RET:" TX OF H " D=[" TD OF H "] C=" K
               " X1=" TT-X OF H (1)
           IF TT-O OF H (1) = O
               DISPLAY "SAMEOBJ"
           ELSE
               DISPLAY "OTHER"
           END-IF
           GOBACK.
       END PROGRAM P3139M.
      *>--- test
      *> id: pb3139_strong_vlg_pointer_call
      *> rules: [SR-14.8.2.2-2, GR-14.9.25.4-9]
      *> accept: [2014, 2023]
      *> main: yes
      *>---
      *> kb/Work PB3139 - a STRONGLY-TYPED VARIABLE-LENGTH group whose
      *> members include POINTER leaves (one in a dynamic-capacity
      *> table's element) crosses a program activation BY REFERENCE, BY
      *> CONTENT and as a RETURNING item, is a user-defined function's
      *> result, and is moved whole.
      *> cite.py --check 14.8.2.2 "If either the formal parameter or the
      *>   corresponding argument is a strongly-typed group item, both
      *>   shall be of the same type" -> OK 14.8.2.2 2)
      *> cite.py --check 13.18.60.3 "subordinate to a type declaration
      *>   that includes the STRONG phrase" -> OK 13.18.60.3 14)
      *> cite.py --check 8.5.1.12.1 "a group item whose data description
      *>   has at least one dynamic-length elementary item or
      *>   dynamic-capacity table as a subordinate item" -> OK
      *> cite.py --check 14.2.3 "operates as if the formal parameter
      *>   occupies the same storage area as the argument" -> OK
      *>   14.2.3 8)
      *> cite.py --check 14.2.3 "allocated by the activating runtime
      *>   element" -> OK 14.2.3 9)
      *> cite.py --check 14.6.5 "the content of the data item referenced
      *>   by that RETURNING phrase" -> OK 14.6.5
      *> cite.py --check 14.9.25.3 "be described as a group item of the
      *>   same type" -> OK 14.9.25.3 2)
      *> cite.py --check 14.6.9.2 "The operation recreates or overwrites
      *>   the receiving table with a copy of the sending table" -> OK
      *> Every pair is of the one type TG, so the source conforms;
      *> before the fix the CALL drew COBOL1688 (and the prototype
      *> against its definition COBOL1513), and the MOVE was a
      *> run-time abort.
      *> DERIVATION (G holds TA "hello", TP -> X "DATA", TN 05, two
      *> occurrences of TT: "ab", and "cd" whose TT-P -> W "WWWW"):
      *>   SUB  the callee sees all of it: SUB [hello] 05 2 cd WWWW.
      *>   COPY MOVE LK-G TO C (same type, GR9 a)): C gets the content,
      *>        both occurrences and the reference: COPY 2 ab WWWW.
      *>   CON  BY CONTENT the callee's record is a copy (GR9): its MOVE
      *>        "world!", ADD 1 and its reference to TT-X (3), which
      *>        creates a third occurrence (8.5.1.9.3), reach only the
      *>        copy: CON [hello] 05 2 abcd.
      *>   RET  14.6.5 places LK-R's content in R: C's content (taken
      *>        before the ADD), TA "ret-val" and TT-P (1) -> Y "YYYY":
      *>        RET [ret-val] 05 2 ab YYYY.
      *>   REF  BY REFERENCE the callee's stores are G's (GR8):
      *>        REF [world!] 06 3 abcdef.
      *>   FUN  MOVE of the function's result (same type): its TA "fun",
      *>        one occurrence "zz" whose TT-P -> the function's own
      *>        "FFFF": FUN [fun] 1 zz FFFF.
      *> Dynamic-length items and dynamic-capacity tables: COBOL 2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3139S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 TP USAGE POINTER.
          05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 5.
             10 TT-X PIC X(2).
             10 TT-P USAGE POINTER.
          05 TN PIC 9(2).
       01 LK-G TYPE TG.
       01 LK-R TYPE TG.
       PROCEDURE DIVISION USING LK-G RETURNING LK-R.
       END PROGRAM P3139S.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P3139F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 TP USAGE POINTER.
          05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 5.
             10 TT-X PIC X(2).
             10 TT-P USAGE POINTER.
          05 TN PIC 9(2).
       01 F-Z PIC X(4) VALUE "FFFF".
       LINKAGE SECTION.
       01 LF TYPE TG.
       PROCEDURE DIVISION RETURNING LF.
           MOVE "fun" TO TA OF LF
           MOVE "zz" TO TT-X OF LF (1)
           SET TT-P OF LF (1) TO ADDRESS OF F-Z
           GOBACK.
       END FUNCTION P3139F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3139A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P3139S
           FUNCTION P3139F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 TP USAGE POINTER.
          05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 5.
             10 TT-X PIC X(2).
             10 TT-P USAGE POINTER.
          05 TN PIC 9(2).
       01 G TYPE TG.
       01 R TYPE TG.
       01 F2 TYPE TG.
       01 X PIC X(4) VALUE "DATA".
       01 W PIC X(4) VALUE "WWWW".
       01 B PIC X(4) BASED.
       01 K PIC Z.
       01 D PIC X(2).
       PROCEDURE DIVISION.
           MOVE "hello" TO TA OF G
           SET TP OF G TO ADDRESS OF X
           MOVE 5 TO TN OF G
           MOVE "ab" TO TT-X OF G (1)
           MOVE "cd" TO TT-X OF G (2)
           SET TT-P OF G (2) TO ADDRESS OF W
           CALL P3139S USING BY CONTENT G RETURNING R
           MOVE TC OF G TO K
           MOVE TN OF G TO D
           DISPLAY "CON [" TA OF G "] " D " " K " "
               TT-X OF G (1) TT-X OF G (2)
           MOVE TC OF R TO K
           MOVE TN OF R TO D
           SET ADDRESS OF B TO TT-P OF R (1)
           DISPLAY "RET [" TA OF R "] " D " " K " "
               TT-X OF R (1) " " B
           CALL P3139S USING BY REFERENCE G RETURNING R
           MOVE TC OF G TO K
           MOVE TN OF G TO D
           DISPLAY "REF [" TA OF G "] " D " " K " "
               TT-X OF G (1) TT-X OF G (2) TT-X OF G (3)
           MOVE FUNCTION P3139F TO F2
           MOVE TC OF F2 TO K
           SET ADDRESS OF B TO TT-P OF F2 (1)
           DISPLAY "FUN [" TA OF F2 "] " K " " TT-X OF F2 (1) " " B
           STOP RUN.
       END PROGRAM P3139A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3139S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 TP USAGE POINTER.
          05 TT OCCURS DYNAMIC CAPACITY IN TC FROM 1 TO 5.
             10 TT-X PIC X(2).
             10 TT-P USAGE POINTER.
          05 TN PIC 9(2).
       01 Y PIC X(4) VALUE "YYYY".
       01 C TYPE TG.
       01 K PIC Z.
       01 D PIC X(2).
       LINKAGE SECTION.
       01 LK-G TYPE TG.
       01 LK-R TYPE TG.
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION USING LK-G RETURNING LK-R.
           SET ADDRESS OF B TO TT-P OF LK-G (2)
           MOVE TC OF LK-G TO K
           MOVE TN OF LK-G TO D
           DISPLAY "SUB [" TA OF LK-G "] " D " " K " "
               TT-X OF LK-G (2) " " B
           MOVE LK-G TO C
           MOVE "world!" TO TA OF LK-G
           ADD 1 TO TN OF LK-G
           MOVE "ef" TO TT-X OF LK-G (3)
           SET ADDRESS OF B TO TT-P OF C (2)
           MOVE TC OF C TO K
           DISPLAY "COPY " K " " TT-X OF C (1) " " B
           MOVE C TO LK-R
           MOVE "ret-val" TO TA OF LK-R
           SET TT-P OF LK-R (1) TO ADDRESS OF Y
           GOBACK.
       END PROGRAM P3139S.
