      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2inv41-fmt-every-argument-form
      *> rules: [2002-FMT-14.8.22.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.1 - the INVOKE general format: INVOKE
      *> {class-name-1 | identifier-1} {identifier-2 | literal-1}
      *> [USING {[BY REFERENCE] {identifier-3 | OMITTED}
      *>       | [BY CONTENT] {arithmetic-expression-1 |
      *>         boolean-expression-1 | identifier-5 | literal-2}
      *>       | [BY VALUE] {arithmetic-expression-1 | identifier-5 |
      *>         literal-2}} ...] [RETURNING identifier-4].
      *> Every alternative is written once below, each BY keyword
      *> both present and absent, and must be accepted.
      *> Values follow §2002:14.1.3 GR8 (by reference: same storage),
      *> GR9 (by content: a copy made by COMPUTE for a numeric formal,
      *> MOVE otherwise), §2002:14.8.22.3 GR2 (identifier-2's content
      *> names the method), GR8 (RETURNING) and GR9 with
      *> §2002:8.8.4.1.7 (OMITTED makes "X IS OMITTED" true).
      *> ADDR adds 1 to X (by reference), returns X + Y + Z and then
      *> zeroes its copy Y; MULU returns X * Y; OPT shows its formals.
      *> EXPECTED:
      *>   1 A=005 R=035       class-name-1 + literal-1 + RETURNING;
      *>                       identifier-1 (universal OU) +
      *>                       identifier-2 MN ("MULU"); BY REFERENCE
      *>                       identifier-3 A B R: R = 5 * 7
      *>   2 A=006 B=007 R=017 BY REFERENCE A (6), BY CONTENT
      *>                       arithmetic-expression B + 1 (8), BY VALUE
      *>                       literal-2 3: 6 + 8 + 3; B untouched
      *>   3 A=007 R=031       keywordless A (BY REFERENCE implied,
      *>                       §2002:14.8.22.2 SR14), BY CONTENT
      *>                       literal-2 10, BY VALUE
      *>                       arithmetic-expression B * 2 (14)
      *>   4 A=008 B=007 R=022 BY CONTENT identifier-5 B (7) and BY
      *>                       VALUE identifier-5 B (7): 8 + 7 + 7
      *>   (5) OPT OMITTED Q=1010 OMITTED, BY CONTENT identifier-5 BB
      *>   (6) OPT OMITTED Q=0010 BY REFERENCE OMITTED, BY CONTENT
      *>                          boolean-expression BB B-AND B"0110"
      *>   (7) OPT X=008 Q=0001   BY REFERENCE A, BY CONTENT literal-2
      *>                          B"0001"
      *>   5 A=009 R=033       every argument keywordless, so its manner
      *>                       follows §2002:14.8.22.3 GR6: A meets SR9
      *>                       and SR10 against BY REFERENCE X (GR6a1,
      *>                       A = 9); literal-2 10 does not, so BY
      *>                       CONTENT (GR6a2, Y = 10); arithmetic-
      *>                       expression B * 2 meets BY VALUE Z (GR6b,
      *>                       Z = 14): 9 + 10 + 14
      *>   (9) OPT X=009 Q=0010   keywordless A (BY REFERENCE) and
      *>                          keywordless boolean-expression
      *>                          BB B-AND B"0110" (BY CONTENT, GR6a2)
      *> Why each leg can fail: any alternative refused, an argument
      *> passed in the wrong manner (A, B or R differ), an expression
      *> mis-evaluated, or OMITTED not seen as omitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV41.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV41C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE G2INV41C.
       01 OU USAGE OBJECT REFERENCE.
       01 MN PIC X(4) VALUE "MULU".
       01 A  PIC 9(3) VALUE 5.
       01 B  PIC 9(3) VALUE 7.
       01 R  PIC 9(3) VALUE 0.
       01 BB PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV41C "NEW" RETURNING OB.
           SET OU TO OB.
           INVOKE OU MN USING BY REFERENCE A B R.
           DISPLAY "1 A=" A " R=" R.
           INVOKE OB "ADDR" USING BY REFERENCE A BY CONTENT B + 1
               BY VALUE 3 RETURNING R.
           DISPLAY "2 A=" A " B=" B " R=" R.
           INVOKE OB "ADDR" USING A BY CONTENT 10 BY VALUE B * 2
               RETURNING R.
           DISPLAY "3 A=" A " R=" R.
           INVOKE OB "ADDR" USING A BY CONTENT B BY VALUE B
               RETURNING R.
           DISPLAY "4 A=" A " B=" B " R=" R.
           INVOKE OB "OPT" USING OMITTED BY CONTENT BB.
           INVOKE OB "OPT" USING BY REFERENCE OMITTED
               BY CONTENT BB B-AND B"0110".
           INVOKE OB "OPT" USING BY REFERENCE A BY CONTENT B"0001".
           INVOKE OB "ADDR" USING A 10 B * 2 RETURNING R.
           DISPLAY "5 A=" A " R=" R.
           INVOKE OB "OPT" USING A BB B-AND B"0110".
           GOBACK.
       END PROGRAM G2INV41.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV41C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ADDR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X  PIC 9(3).
       01 Y  PIC 9(3).
       01 Z  PIC 9(3).
       01 RR PIC 9(3).
       PROCEDURE DIVISION USING BY REFERENCE X Y BY VALUE Z
               RETURNING RR.
           ADD 1 TO X.
           COMPUTE RR = X + Y + Z.
           MOVE 0 TO Y.
       END METHOD ADDR.
       METHOD-ID. MULU.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X  PIC 9(3).
       01 Y  PIC 9(3).
       01 RR PIC 9(3).
       PROCEDURE DIVISION USING X Y RR.
           COMPUTE RR = X * Y.
       END METHOD MULU.
       METHOD-ID. OPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(3).
       01 Q PIC 1(4).
       PROCEDURE DIVISION USING OPTIONAL X Q.
           IF X IS OMITTED
               DISPLAY "OPT OMITTED Q=" Q
           ELSE
               DISPLAY "OPT X=" X " Q=" Q
           END-IF.
       END METHOD OPT.
       END OBJECT.
       END CLASS G2INV41C.
      *>--- test
      *> id: g2inv08-activating-runtime-element
      *> rules: [2002-GR-14.8.22.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.3 GR1 - "The instance of the program, function,
      *> or method that executes the INVOKE statement is the activating
      *> runtime element." With §2002:14.8.22.3 GR7d/GR7e, control
      *> passes to the invoked method and, on return, "control is
      *> transferred to the end of the INVOKE statement" in that
      *> activating element. Three activators are exercised:
      *>   the program G2INV08 (P1/P2/P3 around its INVOKEs),
      *>   the method MA of instance A (MA-IN A / MA-OUT A around an
      *>     INVOKE of instance B and an INVOKE SELF: after each return
      *>     MA continues in instance A, so MA-OUT shows A, not B),
      *>   the user-defined function G2INV08F (F-IN / F-OUT, then R=7).
      *> A wrong activator (control resuming in the invoked instance,
      *> or not returning) changes or drops a line.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2INV08F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV08C.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 FO USAGE OBJECT REFERENCE G2INV08C.
       LINKAGE SECTION.
       01 FR PIC 9.
       PROCEDURE DIVISION RETURNING FR.
       MAIN.
           DISPLAY "F-IN".
           INVOKE G2INV08C "NEW" RETURNING FO.
           INVOKE FO "SETID" USING "F".
           INVOKE FO "MB".
           DISPLAY "F-OUT".
           MOVE 7 TO FR.
       END FUNCTION G2INV08F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV08C
           FUNCTION G2INV08F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE G2INV08C.
       01 O2 USAGE OBJECT REFERENCE G2INV08C.
       01 R  PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "P1".
           INVOKE G2INV08C "NEW" RETURNING O1.
           INVOKE O1 "SETID" USING "A".
           INVOKE G2INV08C "NEW" RETURNING O2.
           INVOKE O2 "SETID" USING "B".
           INVOKE O1 "MA" USING O2.
           DISPLAY "P2".
           MOVE FUNCTION G2INV08F () TO R.
           DISPLAY "R=" R.
           DISPLAY "P3".
           GOBACK.
       END PROGRAM G2INV08.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV08C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ID1 PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       METHOD-ID. SETID.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ID PIC X.
       PROCEDURE DIVISION USING LK-ID.
       MAIN.
           MOVE LK-ID TO ID1.
       END METHOD SETID.
       METHOD-ID. MA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-O USAGE OBJECT REFERENCE G2INV08C.
       PROCEDURE DIVISION USING LK-O.
       MAIN.
           DISPLAY "MA-IN " ID1.
           INVOKE LK-O "MB".
           INVOKE SELF "MB".
           DISPLAY "MA-OUT " ID1.
           EXIT METHOD.
       END METHOD MA.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "MB " ID1.
           EXIT METHOD.
           DISPLAY "NOT-REACHED".
       END METHOD MB.
       END OBJECT.
       END CLASS G2INV08C.
      *>--- test
      *> id: g2inv43-cd-null-receiver
      *> rules: [2002-GR-14.8.22.3-5]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.8.22.3 GR5 - "If identifier-1 is null, the EC-OO-NULL
      *> exception condition is set to exist and execution of the
      *> INVOKE statement is terminated." Identifier-1 here is OR1, a
      *> level-1 object reference record under a 2002 output CD
      *> (§2002:13.16.58.2 SR13; kb/Work PB5604), and WO, the same
      *> description in working-storage, is the control. The CD
      *> facility is obsolete at 2002 (COBOL0903 warning; the case is
      *> accepted). >>TURN enables the checking, the USE declarative
      *> runs for the raised condition and RESUME AT NEXT STATEMENT
      *> continues after the terminated INVOKE.
      *> EXPECTED:
      *>   HANDLED=EC-OO-NULL  INVOKE OR1 "PING" with OR1 null: PING is
      *>                       never activated (no PINGED line)
      *>   AFTER1 R=KEEP       the INVOKE was terminated, so its
      *>                       RETURNING item R was never stored
      *>   HANDLED=EC-OO-NULL  the same through WO
      *>   AFTER2
      *>   PINGED              OR1 once it references an object: the
      *>   AFTER3 R=PONG       method runs and returns PONG
      *> Why each leg can fail: a CD object reference refused, the null
      *> INVOKE not raising EC-OO-NULL, a method activated through a
      *> null reference, or R changed by a terminated INVOKE.
       >>TURN EC-OO-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV43.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV43C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC X(4) VALUE "KEEP".
       01 WO USAGE OBJECT REFERENCE G2INV43C.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           TEXT LENGTH IS OTL.
       01 OR1 USAGE OBJECT REFERENCE G2INV43C.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-NULL.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS (1:10).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET OR1 TO NULL.
           INVOKE OR1 "PING" RETURNING R.
           DISPLAY "AFTER1 R=" R.
           SET WO TO NULL.
           INVOKE WO "PING" RETURNING R.
           DISPLAY "AFTER2".
           INVOKE G2INV43C "NEW" RETURNING OR1.
           INVOKE OR1 "PING" RETURNING R.
           DISPLAY "AFTER3 R=" R.
           STOP RUN.
       END PROGRAM G2INV43.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV43C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
           DISPLAY "PINGED".
           MOVE "PONG" TO LR.
       END METHOD PING.
       END OBJECT.
       END CLASS G2INV43C.
      *>--- test
      *> id: g2inv44-cd-receiver-not-object-reference
      *> rules: [2002-SR-14.8.22.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR1 - "Identifier-1 shall be an object
      *> reference." CX is an alphanumeric record item under a 2002
      *> output CD, so the INVOKE CX line is refused at 2002. The
      *> accepted form, a CD object reference as identifier-1, is
      *> g2inv42-cd-operand-reach. Why it can fail: the compiler accepts
      *> a non-object CD item as the receiver or reports another code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV44.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CR.
          05 CX PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CX "PING".
           STOP RUN.
       END PROGRAM G2INV44.
      *>--- test
      *> id: g2inv42-cd-operand-reach
      *> rules: [2002-SR-14.8.22.2-1, 2002-SR-14.8.22.2-4, 2002-SR-14.8.22.2-5, 2002-SR-14.8.22.2-9, 2002-SR-14.8.22.2-11, 2002-SR-14.8.22.2-15, 2002-GR-14.8.22.3-2, 2002-GR-14.8.22.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> INVOKE operands that are communication-section items at 2002:
      *> the record CR under CD CDOUT, the level-1 object reference and
      *> pointer records FO, CO and CP, each alone under its own CD
      *> CDOUT3, CDOUT4 and CDOUT5 (§2002:13.16.58.2 SR13 puts USAGE
      *> OBJECT REFERENCE at level 1; kb/Work PB5604). Each has its own
      *> CD because records under one output CD implicitly redefine one
      *> record area (§2002:A.1.2.2 SR9), so they would overlap RV, BR,
      *> BV and MN and the results could not be derived. And
      *> the TEXT LENGTH item OTL of CD CDOUT2 (§2002:A.1.2.3 GR16 b:
      *> "an integer of 4 digits, without an operational sign").
      *> The CD facility is obsolete at 2002 (COBOL0903 warning; the
      *> case is accepted).
      *> §2002:14.8.22.2 SR1 "Identifier-1 shall be an object
      *>   reference": the CD object references FO and CO are
      *>   identifier-1 (every INVOKE but leg 7 and the one in TRYA2).
      *> SR4 a) "literal-1 shall be the name of a method contained in
      *>   the factory interface of that class-name": FO is FACTORY OF
      *>   G2INV42C and NEW is a factory method (its result CO serves
      *>   every later leg). SR4 b) CO is described with G2INV42C, so
      *>   GET7, SET42, TWICE, ISSELF, SHOWP, SHOWR and TRYA2 are names
      *>   in its instance interface.
      *> SR5 a) BY CONTENT / BY REFERENCE arguments meet a BY REFERENCE
      *>   formal (legs 3, 4, 10, 12); b) BY VALUE meets a BY VALUE
      *>   formal (5, 8, 9); c) 14.7 conformance: PICTURE 9(4) both
      *>   sides, pointer to pointer, object reference to universal.
      *> SR9 "Identifier-3 shall be an address-identifier or shall
      *>   reference a data item defined in the ... communication
      *>   section": BR (legs 2, 4, 7), OTL (12), and the
      *>   address-identifier ADDRESS OF WX (10, 11; WX is in
      *>   working-storage because §2002:8.4.2.11.2 SR1 does not admit
      *>   a communication-section operand of ADDRESS OF).
      *> SR11 "Identifier-4 shall reference a data item defined in the
      *>   ... communication section": CO (NEW), RV (1, 5, 6, 14) and
      *>   OTL (13).
      *> SR15 "identifier-5 shall be of class numeric, object or
      *>   pointer": BV numeric (5, 6), CO object (8), CP pointer (9).
      *> §2002:14.8.22.3 GR2: FO identifies the factory object and CO
      *>   an instance object; the content of identifier-2, the CD item
      *>   MN ("SET42"), names the method (leg 7).
      *> GR6 a) 1. keywordless BR meets SR9 and SR10: BY REFERENCE
      *>   (leg 2: SET42's MOVE is seen). a) 2. keywordless OW, in the
      *>   instance object's working-storage, does not meet SR10: BY
      *>   CONTENT (leg 14: OW keeps 0001). b) keywordless BV with a
      *>   BY VALUE formal: BY VALUE (leg 6: TWICE's MOVE 0 not seen).
      *> EXPECTED (by reference the formal shares the argument's
      *> storage, by content or value it is a copy: §2002:14.1.3 GR8,
      *> GR9):
      *>   1 RV=0007        2 BR=0042        3 BR=0001 (BY CONTENT)
      *>   4 BR=0042        5 RV=0010 BV=0005
      *>   6 RV=0010 BV=0005 (keywordless, BY VALUE assumed)
      *>   7 BR=0042        8 SELF=Y         9 P=WXYZ
      *>   10 R=WXYZ        11 R=WXYZ        12 OTL=0042
      *>   13 OTL=0007      14 RV=0001
      *> Why each leg can fail: a CD item refused in any position, a
      *> wrong passing manner (BR, BV or the RV of leg 14 differ), or a
      *> wrong method resolved through FO, CO or MN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV42.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV42C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 FL PIC X VALUE "?".
       01 WR PIC X(4) VALUE SPACES.
       01 WX PIC X(4) VALUE "WXYZ".
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CR.
          05 RV PIC 9(4) VALUE 0.
          05 BR PIC 9(4) VALUE 1.
          05 BV PIC 9(4) VALUE 5.
          05 MN PIC X(5) VALUE "SET42".
       CD CDOUT3 FOR OUTPUT.
       01 FO USAGE OBJECT REFERENCE FACTORY OF G2INV42C.
       CD CDOUT4 FOR OUTPUT.
       01 CO USAGE OBJECT REFERENCE G2INV42C.
       CD CDOUT5 FOR OUTPUT.
       01 CP USAGE POINTER.
       CD CDOUT2 FOR OUTPUT
           TEXT LENGTH IS OTL.
       PROCEDURE DIVISION.
       MAIN.
           SET FO TO G2INV42C.
           INVOKE FO "NEW" RETURNING CO.
           INVOKE CO "GET7" RETURNING RV.
           DISPLAY "1 RV=" RV.
           INVOKE CO "SET42" USING BR.
           DISPLAY "2 BR=" BR.
           MOVE 1 TO BR.
           INVOKE CO "SET42" USING BY CONTENT BR.
           DISPLAY "3 BR=" BR.
           INVOKE CO "SET42" USING BY REFERENCE BR.
           DISPLAY "4 BR=" BR.
           INVOKE CO "TWICE" USING BY VALUE BV RETURNING RV.
           DISPLAY "5 RV=" RV " BV=" BV.
           MOVE 0 TO RV.
           INVOKE CO "TWICE" USING BV RETURNING RV.
           DISPLAY "6 RV=" RV " BV=" BV.
           SET U TO CO.
           MOVE 1 TO BR.
           INVOKE U MN USING BR.
           DISPLAY "7 BR=" BR.
           INVOKE CO "ISSELF" USING BY VALUE CO RETURNING FL.
           DISPLAY "8 SELF=" FL.
           SET CP TO ADDRESS OF WX.
           INVOKE CO "SHOWP" USING BY VALUE CP RETURNING WR.
           DISPLAY "9 P=" WR.
           MOVE SPACES TO WR.
           INVOKE CO "SHOWR" USING BY CONTENT ADDRESS OF WX
               RETURNING WR.
           DISPLAY "10 R=" WR.
           MOVE SPACES TO WR.
           INVOKE CO "SHOWR" USING ADDRESS OF WX RETURNING WR.
           DISPLAY "11 R=" WR.
           MOVE 0 TO OTL.
           INVOKE CO "SET42" USING BY REFERENCE OTL.
           DISPLAY "12 OTL=" OTL.
           MOVE 0 TO OTL.
           INVOKE CO "GET7" RETURNING OTL.
           DISPLAY "13 OTL=" OTL.
           MOVE 0 TO RV.
           INVOKE CO "TRYA2" RETURNING RV.
           DISPLAY "14 RV=" RV.
           GOBACK.
       END PROGRAM G2INV42.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV42C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OW PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       METHOD-ID. GET7.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION RETURNING LR.
           MOVE 7 TO LR.
       END METHOD GET7.
       METHOD-ID. SET42.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP PIC 9(4).
       PROCEDURE DIVISION USING LP.
           MOVE 42 TO LP.
       END METHOD SET42.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4).
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LV RETURNING LR.
           COMPUTE LR = LV * 2.
           MOVE 0 TO LV.
       END METHOD TWICE.
       METHOD-ID. ISSELF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LO USAGE OBJECT REFERENCE.
       01 LF PIC X.
       PROCEDURE DIVISION USING BY VALUE LO RETURNING LF.
           IF LO = SELF
               MOVE "Y" TO LF
           ELSE
               MOVE "N" TO LF
           END-IF.
       END METHOD ISSELF.
       METHOD-ID. SHOWP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LB PIC X(4) BASED.
       LINKAGE SECTION.
       01 LQ USAGE POINTER.
       01 LR PIC X(4).
       PROCEDURE DIVISION USING BY VALUE LQ RETURNING LR.
           SET ADDRESS OF LB TO LQ.
           MOVE LB TO LR.
       END METHOD SHOWP.
       METHOD-ID. SHOWR.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LB PIC X(4) BASED.
       LINKAGE SECTION.
       01 LQ USAGE POINTER.
       01 LR PIC X(4).
       PROCEDURE DIVISION USING LQ RETURNING LR.
           SET ADDRESS OF LB TO LQ.
           MOVE LB TO LR.
       END METHOD SHOWR.
       METHOD-ID. TRYA2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION RETURNING LR.
           INVOKE SELF "SET42" USING OW.
           MOVE OW TO LR.
       END METHOD TRYA2.
       END OBJECT.
       END CLASS G2INV42C.
      *>--- test
      *> id: g2inv04-sr10-instance-ws-by-reference
      *> rules: [2002-SR-14.8.22.2-10]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR10 - "Identifier-3 shall not reference a
      *> data item defined in the file or working-storage section of a
      *> factory or instance object". OD is in the instance
      *> object's working-storage and is written BY REFERENCE, so it is
      *> identifier-3: refused at the INVOKE line in RUNIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV12.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV04C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE G2INV04C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV04C "NEW" RETURNING T.
           INVOKE T "RUNIT".
           STOP RUN.
       END PROGRAM G2INV12.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV04C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OD PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SELF "BUMP" USING BY REFERENCE OD.
           DISPLAY "OD=" OD.
       END METHOD RUNIT.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
       MAIN.
           ADD 1 TO LK-N.
       END METHOD BUMP.
       END OBJECT.
       END CLASS G2INV04C.
      *>--- test
      *> id: g2inv05-sr10-factory-ws-by-reference
      *> rules: [2002-SR-14.8.22.2-10]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR10 - "Identifier-3 shall not reference a
      *> data item defined in the file or working-storage section of a
      *> factory or instance object". FD1 is in the factory
      *> object's working-storage and is written BY REFERENCE, so it is
      *> identifier-3: refused at the INVOKE line in FRUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV05C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV05C "FRUN".
           STOP RUN.
       END PROGRAM G2INV05.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV05C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FD1 PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
       METHOD-ID. FRUN.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SELF "FBUMP" USING BY REFERENCE FD1.
           DISPLAY "FD1=" FD1.
       END METHOD FRUN.
       METHOD-ID. FBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
       MAIN.
           ADD 1 TO LK-N.
       END METHOD FBUMP.
       END FACTORY.
       END CLASS G2INV05C.
      *>--- test
      *> id: g2inv06-sr10-instance-file-section-by-reference
      *> rules: [2002-SR-14.8.22.2-10]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR10 - "Identifier-3 shall not reference a
      *> data item defined in the file or working-storage section of a
      *> factory or instance object". OF1-REC is a
      *> record in the instance object's file section and is written
      *> BY REFERENCE, so it is identifier-3: refused at the INVOKE
      *> line in RUNIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV06C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE G2INV06C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV06C "NEW" RETURNING T.
           INVOKE T "RUNIT".
           STOP RUN.
       END PROGRAM G2INV06.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV06C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OF1 ASSIGN TO "g2inv06.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  OF1.
       01  OF1-REC PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SELF "TAKE" USING BY REFERENCE OF1-REC.
       END METHOD RUNIT.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X(4).
       PROCEDURE DIVISION USING LK-X.
       MAIN.
           MOVE "ZZZZ" TO LK-X.
       END METHOD TAKE.
       END OBJECT.
       END CLASS G2INV06C.
      *>--- test
      *> id: g2inv07-sr10-instance-ws-universal-receiver
      *> rules: [2002-SR-14.8.22.2-10]
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR10 - "Identifier-3 shall not reference a
      *> data item defined in the file or working-storage section of a
      *> factory or instance object". LU is universal,
      *> so by §2002:14.8.22.2 SR6 the bare argument OD is passed BY
      *> REFERENCE (assumed implicitly): OD, in the instance object's
      *> working-storage, is identifier-3 and is refused at the INVOKE
      *> line in RUNIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INV07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2INV07C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE G2INV07C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2INV07C "NEW" RETURNING T.
           INVOKE T "RUNIT".
           STOP RUN.
       END PROGRAM G2INV07.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2INV07C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OD PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LU USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           SET LU TO SELF.
           INVOKE LU "BUMP" USING OD.
           DISPLAY "OD=" OD.
       END METHOD RUNIT.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
       MAIN.
           ADD 1 TO LK-N.
       END METHOD BUMP.
       END OBJECT.
       END CLASS G2INV07C.
      *>--- test
      *> id: pb5610-factory-ws-invoke-arg-below-2002
      *> rules: [2002-SR-14.8.22.2-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5610 - the edition floor of the positive golden
      *> pb5610_factory_ws_invoke_arg: CLASS-ID, FACTORY and INVOKE are
      *> COBOL 2002 features, so the program cannot be written at
      *> --std 85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5610M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P5610D.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P5610D "FRUN".
           STOP RUN.
       END PROGRAM PB5610M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P5610B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. BBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N.
       END METHOD BBUMP.
       END FACTORY.
       END CLASS P5610B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P5610D INHERITS FROM P5610B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P5610B
           CLASS P5610D.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FD1 PIC 9(2) VALUE 5.
       01 FREF USAGE OBJECT REFERENCE FACTORY OF P5610D.
       PROCEDURE DIVISION.
       METHOD-ID. FRUN.
       PROCEDURE DIVISION.
           INVOKE SELF "FBUMP" USING FD1.
           DISPLAY "SELF FD1=" FD1.
           INVOKE SUPER "BBUMP" USING FD1.
           DISPLAY "SUPER FD1=" FD1.
           INVOKE P5610D "FBUMP" USING FD1.
           DISPLAY "CLASS FD1=" FD1.
           SET FREF TO P5610D.
           INVOKE FREF "FBUMP" USING FD1.
           DISPLAY "FREF FD1=" FD1.
       END METHOD FRUN.
       METHOD-ID. FBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N.
       END METHOD FBUMP.
       END FACTORY.
       END CLASS P5610D.
      *>--- test
      *> id: pb5610_factory_ws_invoke_arg
      *> rules: [2002-SR-14.8.22.2-10, 2002-SR-14.8.22.2-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5610 - a factory method INVOKEs a factory method with
      *> a bare numeric factory working-storage item (FD1).
      *> §2002:14.8.22.2 SR10: identifier-3 shall not reference a data
      *> item defined in the working-storage section of a factory or
      *> instance object, so the item cannot cross BY REFERENCE; a
      *> keyword-less argument is BY REFERENCE only when valid for
      *> being passed by reference (SR14 a), so it crosses BY CONTENT
      *> and the callee's ADD 1 is invisible to the caller. Each form
      *> below reaches the callee's formal profile through the type
      *> that declares it (the factory half): INVOKE SELF in a factory
      *> method, INVOKE SUPER to an inherited factory method, INVOKE
      *> class-name, and INVOKE through a FACTORY OF reference.
      *>   SELF   : FD1 stays 05
      *>   SUPER  : FD1 stays 05
      *>   class  : FD1 stays 05
      *>   FACTORY OF reference : FD1 stays 05
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5610M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P5610D.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P5610D "FRUN".
           GOBACK.
       END PROGRAM PB5610M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P5610B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. BBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N.
       END METHOD BBUMP.
       END FACTORY.
       END CLASS P5610B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P5610D INHERITS FROM P5610B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P5610B
           CLASS P5610D.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FD1 PIC 9(2) VALUE 5.
       01 FREF USAGE OBJECT REFERENCE FACTORY OF P5610D.
       PROCEDURE DIVISION.
       METHOD-ID. FRUN.
       PROCEDURE DIVISION.
           INVOKE SELF "FBUMP" USING FD1.
           DISPLAY "SELF FD1=" FD1.
           INVOKE SUPER "BBUMP" USING FD1.
           DISPLAY "SUPER FD1=" FD1.
           INVOKE P5610D "FBUMP" USING FD1.
           DISPLAY "CLASS FD1=" FD1.
           SET FREF TO P5610D.
           INVOKE FREF "FBUMP" USING FD1.
           DISPLAY "FREF FD1=" FD1.
       END METHOD FRUN.
       METHOD-ID. FBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N.
       END METHOD FBUMP.
       END FACTORY.
       END CLASS P5610D.
      *>--- test
      *> id: pb5617-cd-implicit-field-by-reference-and-returning
      *> rules: [2002-SR-14.8.22.2-14, 2002-GR-14.8.22.3-3, 2002-GR-14.8.22.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5617 - an output CD's TEXT LENGTH and STATUS KEY are
      *> implicitly described as "02 data-name PICTURE 9(4)" and
      *> "PICTURE XX" (2002 A.1.2.3 GR16), so they carry the same
      *> PICTURE, USAGE and SIGN as a PIC 9(4) and a PIC XX formal
      *> parameter (14.7.1.2.1): they may be an INVOKE's RETURNING item
      *> and an argument of INVOKE (BY REFERENCE implied) and of CALL.
      *> GET42 returns 42; BUMP and PB5617S add 1 to their first
      *> parameter, PB5617S also moving NO to its second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5617A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5617C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE PB5617C.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT
           TEXT LENGTH IS OTL
           STATUS KEY IS OST.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB5617C "NEW" RETURNING O.
           INVOKE O "GET42" RETURNING OTL.
           DISPLAY "TL=" OTL.
           INVOKE O "BUMP" USING OTL.
           DISPLAY "TL=" OTL.
           MOVE "OK" TO OST.
           CALL "PB5617S" USING BY REFERENCE OTL OST.
           DISPLAY "TL=" OTL " ST=" OST.
           GOBACK.
       END PROGRAM PB5617A.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5617S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC 9(4).
       01 L2 PIC XX.
       PROCEDURE DIVISION USING L1 L2.
       MAIN.
           ADD 1 TO L1.
           MOVE "NO" TO L2.
           EXIT PROGRAM.
       END PROGRAM PB5617S.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB5617C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET42.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION RETURNING LR.
       MAIN.
           MOVE 42 TO LR.
       END METHOD GET42.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC 9(4).
       PROCEDURE DIVISION USING LA.
       MAIN.
           ADD 1 TO LA.
       END METHOD BUMP.
       END OBJECT.
       END CLASS PB5617C.
