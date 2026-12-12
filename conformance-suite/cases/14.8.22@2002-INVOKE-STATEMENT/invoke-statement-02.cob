      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-invoke-literal1-numeric
      *> rules: [2002-SR-14.8.22.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR2 - "Literal-1 shall be of class alphanumeric
      *> or national." The numeric literal 123 as the method name is of
      *> class numeric, so the INVOKE at line 21 is refused at 2002
      *> (COBOL0823). The accepted alphanumeric and national forms are
      *> g2-invoke-cd-receiving-operands (A1, A5). Why it can fail: the
      *> compiler accepts the numeric literal or reports another code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           IF O NOT = NULL
               INVOKE O 123
           END-IF.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2INV02.
      *>--- test
      *> id: g2-invoke-cd-receiving-operands
      *> rules: [2002-SR-14.8.22.2-2, 2002-SR-14.8.22.2-6, 2002-SR-14.8.22.2-19, 2002-SR-14.8.22.2-21]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> INVOKE arguments and RETURNING items that are record items
      *> under a 2002 CD entry: §2002:14.8.22.2 SR9 and SR11 admit
      *> "communication section" items as identifier-3 and
      *> identifier-4. The CD facility is obsolete at 2002 (COBOL0903
      *> warning, the case is still accepted).
      *> §2002:14.8.22.2 SR2 - "Literal-1 shall be of class
      *> alphanumeric or national": an alphanumeric literal-1 "SETIT"
      *> (A1-A4, A6) and a national literal-1 N"GETIT" (A5) both name
      *> the method (§2002:14.8.22.3 GR2a).
      *> §2002:14.8.22.2 SR6 - through a universal object reference
      *> "the BY REFERENCE phrase, if not specified explicitly, is
      *> assumed implicitly": A2 (no BY phrase) and A6 (explicit BY
      *> REFERENCE) pass the CD item R2/R6 by reference.
      *> §2002:14.8.22.2 SR19 - "If identifier-3 does not reference an
      *> address-identifier, identifier-3 is a receiving operand": the
      *> CD items R1, R2, R3, R6 passed by reference receive the
      *> method's MOVE (A1, A2, A3, A6).
      *> §2002:14.8.22.2 SR21 - "Identifier-4 is a receiving operand":
      *> the CD item R5 receives GETIT's result (§2002:14.8.22.3 GR8).
      *> By reference "the activated runtime element operates as if the
      *> formal parameter occupies the same storage area as the
      *> argument" (§2002:14.1.3 GR8), so SETIT's MOVE "ZZZZ" TO P is
      *> seen in the caller's item.
      *> EXPECTED:
      *>   A1=[ZZZZ] typed O, no BY phrase: R1 meets SR9, the formal is
      *>             BY REFERENCE, so BY REFERENCE is assumed
      *>             (§2002:14.8.22.3 GR6a.1)
      *>   A2=[ZZZZ] universal U, no BY phrase: BY REFERENCE (SR6)
      *>   A3=[ZZZZ] typed O, BY REFERENCE R3 (SR19)
      *>   A4=[CCCC] typed O, BY CONTENT R4: the control - a copy is
      *>             passed, the CD item is unchanged
      *>   A5=[RRRR] RETURNING R5 through N"GETIT" (SR2, SR21)
      *>   A6=[ZZZZ] universal U, BY REFERENCE R6 (SR6)
      *> Why each leg can fail: a CD item refused as an argument or
      *> RETURNING item, a universal argument passed by content (A2
      *> would stay BBBB), a national literal-1 not resolved to the
      *> method name, or a result not stored in the CD record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV01C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE G2INV01C.
       01 U  USAGE OBJECT REFERENCE.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           TEXT LENGTH IS OTL.
       01 OUTREC.
          05 R1 PIC X(4).
          05 R2 PIC X(4).
          05 R3 PIC X(4).
          05 R4 PIC X(4).
          05 R5 PIC X(4).
          05 R6 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV01C "NEW" RETURNING O.
           SET U TO O.
           MOVE "AAAA" TO R1.
           INVOKE O "SETIT" USING R1.
           DISPLAY "A1=[" R1 "]".
           MOVE "BBBB" TO R2.
           INVOKE U "SETIT" USING R2.
           DISPLAY "A2=[" R2 "]".
           MOVE "DDDD" TO R3.
           INVOKE O "SETIT" USING BY REFERENCE R3.
           DISPLAY "A3=[" R3 "]".
           MOVE "CCCC" TO R4.
           INVOKE O "SETIT" USING BY CONTENT R4.
           DISPLAY "A4=[" R4 "]".
           MOVE SPACES TO R5.
           INVOKE O N"GETIT" RETURNING R5.
           DISPLAY "A5=[" R5 "]".
           MOVE "EEEE" TO R6.
           INVOKE U "SETIT" USING BY REFERENCE R6.
           DISPLAY "A6=[" R6 "]".
           GOBACK.
       END PROGRAM G2INV01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV01C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE "ZZZZ" TO P.
       END METHOD SETIT.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV PIC X(4).
       PROCEDURE DIVISION RETURNING RV.
           MOVE "RRRR" TO RV.
       END METHOD GETIT.
       END OBJECT.
       END CLASS G2INV01C.
      *>--- test
      *> id: g2inv-sr20-cd-sending-operands
      *> rules: [2002-SR-14.8.22.2-20]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR20 - "Identifier-5 and any identifier
      *>   specified in arithmetic-expression-1 or boolean-expression-1
      *>   is a sending operand." §2002:14.8.22.3 GR7a: identifier-5
      *>   and the expressions are evaluated at the beginning of the
      *>   INVOKE and their values "are made available to the invoked
      *>   method". Every operand here is an item of a 2002 output CD
      *>   (the communication-section reach the 2023 twin lacks): the
      *>   CD record items R4, RN, RB, the level-1 object reference
      *>   record CDOBJ (§2002:14.8.22.2 SR15 admits class object BY
      *>   VALUE) and the CD's implicit TEXT LENGTH item TL.
      *> Each method alters its formal parameter; a sending operand is
      *>   only read, so the caller's item keeps its value:
      *>   R4 BY CONTENT: method sees CCCC, caller still R4=CCCC.
      *>   RN BY VALUE: method sees 0007, caller still RN=0007.
      *>   RN * 2 BY VALUE and RN + 3 BY CONTENT: values 0014, 0010;
      *>     RN (inside the expressions) still 0007.
      *>   RB B-AND B"0110" BY CONTENT with RB = 1010: value 0010;
      *>     RB still 1010.
      *>   TL + 1 BY CONTENT and TL BY VALUE with TL = 5: values
      *>     0006 and 0005; TL still 0005.
      *>   CDOBJ BY VALUE: method sees an object and sets its
      *>     parameter to NULL; CDOBJ still references O (CDOBJ SAME).
      *> §2002:A.1.2.2 SR9: the CD records "implicitly redefine the
      *>   record area established by the output CD entry", which also
      *>   holds TL, so the legs run in an order that never reads an
      *>   item after a write to an overlapping one.
      *> A compiler that passes a CD operand by reference, or refuses
      *>   a CD operand or the level-1 object record, fails a line.
      *> The CD draws the obsolete warning COBOL0903 at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INVS20.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CS20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE G2CS20.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL.
       01  CDREC.
           05 R4 PIC X(4).
           05 RN PIC 9(4).
           05 RB PIC 1(4).
       01  CDOBJ USAGE OBJECT REFERENCE G2CS20.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2CS20 "NEW" RETURNING O
           MOVE "CCCC" TO R4
           INVOKE O "SETX" USING BY CONTENT R4
           DISPLAY "R4=" R4
           MOVE 7 TO RN
           INVOKE O "SETV" USING BY VALUE RN
           DISPLAY "RN=" RN
           INVOKE O "SETV" USING BY VALUE RN * 2
           INVOKE O "SETN" USING BY CONTENT RN + 3
           DISPLAY "RN=" RN
           MOVE B"1010" TO RB
           INVOKE O "SETB" USING BY CONTENT RB B-AND B"0110"
           DISPLAY "RB=" RB
           MOVE 5 TO TL
           INVOKE O "SETN" USING BY CONTENT TL + 1
           INVOKE O "SETV" USING BY VALUE TL
           DISPLAY "TL=" TL
           SET CDOBJ TO O
           INVOKE O "TAKE" USING BY VALUE CDOBJ
           IF CDOBJ = O
               DISPLAY "CDOBJ SAME"
           ELSE
               DISPLAY "CDOBJ CHANGED"
           END-IF
           GOBACK.
       END PROGRAM G2INVS20.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2CS20 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X(4).
       PROCEDURE DIVISION USING LK-X.
           DISPLAY "SETX GOT " LK-X
           MOVE "ZZZZ" TO LK-X.
       END METHOD SETX.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LK-V.
           DISPLAY "SETV GOT " LK-V
           ADD 1 TO LK-V.
       END METHOD SETV.
       METHOD-ID. SETN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       PROCEDURE DIVISION USING LK-N.
           DISPLAY "SETN GOT " LK-N
           ADD 1 TO LK-N.
       END METHOD SETN.
       METHOD-ID. SETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-B PIC 1(4).
       PROCEDURE DIVISION USING LK-B.
           DISPLAY "SETB GOT " LK-B
           MOVE B"1111" TO LK-B.
       END METHOD SETB.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-O USAGE OBJECT REFERENCE G2CS20.
       PROCEDURE DIVISION USING BY VALUE LK-O.
           IF LK-O = NULL
               DISPLAY "TAKE GOT NULL"
           ELSE
               DISPLAY "TAKE GOT OBJECT"
           END-IF
           SET LK-O TO NULL.
       END METHOD TAKE.
       END OBJECT.
       END CLASS G2CS20.
      *>--- test
      *> id: g2-invoke-returning-self
      *> rules: [2002-SR-14.8.22.2-21]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR21 - "Identifier-4 is a receiving operand",
      *> and §2002:8.4.2.8.2 SR2 says of SELF "This identifier format
      *> shall not be specified as a receiving operand", so RETURNING
      *> SELF at line 40 is refused at 2002 (COBOL3978). A legal
      *> RETURNING into a CD record item is g2-invoke-cd-receiving-
      *> operands A5. Why it can fail: the compiler accepts SELF as the
      *> RETURNING item or reports another code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV04.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2INV04.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV04C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MKOBJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RO USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING RO.
           SET RO TO SELF.
       END METHOD MKOBJ.
       METHOD-ID. USEIT.
       PROCEDURE DIVISION.
           INVOKE SELF "MKOBJ" RETURNING SELF.
       END METHOD USEIT.
       END OBJECT.
       END CLASS G2INV04C.
      *>--- test
      *> id: g2inv45-cd-receiver-unknown-method
      *> rules: [2002-SR-14.8.22.2-4]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR4b - "If identifier-1 references an object
      *> reference described with a class-name without the FACTORY
      *> phrase, literal-1 shall be the name of a method contained in
      *> the instance interface of that class-name." CO is a level-1
      *> object reference record under a 2002 output CD described with
      *> G2INV45C, whose instance interface has PING but no NOPE, so
      *> the INVOKE CO "NOPE" line is refused at 2002. The accepted
      *> form is g2inv42-cd-operand-reach. Why it can fail: the
      *> compiler accepts the unknown name for a CD receiver (leaving
      *> it to the runtime) or reports another code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV45.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV45C.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CO USAGE OBJECT REFERENCE G2INV45C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV45C "NEW" RETURNING CO.
           INVOKE CO "NOPE".
           STOP RUN.
       END PROGRAM G2INV45.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV45C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS G2INV45C.
      *>--- test
      *> id: g2-invoke-universal-by-content
      *> rules: [2002-SR-14.8.22.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR6 - "If identifier-1 references a universal
      *> object reference, neither the BY CONTENT nor the BY VALUE phrase
      *> shall be specified". U is a universal object reference, so BY
      *> CONTENT at line 22 is refused at 2002 (COBOL0866). The implied
      *> BY REFERENCE half is g2-invoke-cd-receiving-operands A2 and A6.
      *> Why it can fail: the compiler passes the argument by content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 X PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
           IF U NOT = NULL
               INVOKE U "SETIT" USING BY CONTENT X
           END-IF.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2INV03.
      *>--- test
      *> id: g2inv02-cd-identifier-2-typed-receiver
      *> rules: [2002-SR-14.8.22.2-7]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR7 - "Identifier-2 may be specified only
      *> when identifier-1 is a universal object reference". O is
      *> typed (OBJECT REFERENCE G2INV02C), so INVOKE O MNAME, whose
      *> identifier-2 is a record item under a 2002 CD entry, is
      *> refused at its line. The accepted universal form is
      *> g2inv01-cd-identifier-2-and-single-identifier-args.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV10.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV02C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE G2INV02C.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           TEXT LENGTH IS OTL.
       01 OUTREC.
          05 MNAME PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV02C "NEW" RETURNING O.
           MOVE "GREET" TO MNAME.
           INVOKE O MNAME.
           STOP RUN.
       END PROGRAM G2INV10.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV02C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HI".
       END METHOD GREET.
       END OBJECT.
       END CLASS G2INV02C.
