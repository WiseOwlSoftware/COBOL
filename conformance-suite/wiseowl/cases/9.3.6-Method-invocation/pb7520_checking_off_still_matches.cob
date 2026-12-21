*>--- conformance-case
*> id: pb7520_checking_off_still_matches
*> rules: [GR-9.3.6-L3.3, GR-14.9.23.4-7]
*> accept: {from: 2014}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7520 - --conformance-checking off suppresses a compile-time check; it does not change which
      *> method an INVOKE locates when it runs. 4.2.2: "This warning mechanism shall provide a suboption for
      *> selection or suppression of checking for violations of the set of conformance rules specified in 14.8.2"
      *> (cite.py --check "§2023:4.2.2" -> OK): a suboption of the compile-time warning mechanism, over the
      *> conformance rules alone. Locating the method is a general rule of the INVOKE statement, 14.9.23.4 GR7 b):
      *> "The runtime system attempts to locate the method being invoked" using 9.3.6 (OK §2023:14.9.23.4 GR7b).
      *> Method names are unique in a class, so a method that does not match is rule "6) otherwise, the
      *> EC-OO-METHOD exception condition is set to exist" (OK §2023:9.3.6 GRL2.6): the method does not run and
      *> its arguments are unchanged. The checking for EC-OO is enabled (>>TURN), so the declarative runs and
      *> RESUME continues at the next statement. The match rules asked:
      *>   1) "The number of invocation parameters shall be equal to the number of parameters defined in the
      *>      invoked method" and a returning item on both sides or neither (OK §2023:9.3.6 GRL3.1);
      *>   3) e) BY REFERENCE: the same ALIGNED, ANY LENGTH, ..., PICTURE, SIGN and USAGE clauses (OK §2023:9.3.6 GRL3.3e);
      *>   4) d) BY CONTENT: the formal "may be a receiving data item in a MOVE statement with the parameter of the
      *>      invocation as a sending data item" (OK §2023:9.3.6 GRL3.4d);
      *>   7) the method's returning item "may be a sending item in a MOVE statement" with the invocation's as the
      *>      receiver (OK §2023:9.3.6 GRL3.7).
      *> Each non-match below is a conformance violation the default checking refuses (14.8.2.1's count, 14.8.2.3.2
      *> rule 2's PICTURE, 14.8.3.1's returning item, 14.8.2.3.3 rule 2 d)'s MOVE, 14.8.3.3's description); with the
      *> checking off the program compiles, and none of them is bound to its method.
      *> DERIVATION:
      *>   SHOW  PIC X(4) "WXYZ" into PIC X(3): no match (3 e))         -> HANDLED=EC-OO-METHOD, X4=WXYZ
      *>   NUM   PIC 9(6) 123456 into PIC 9(4): no match (3 e))         -> HANDLED=EC-OO-METHOD, N6=123456
      *>   SHOW  group G "ABC" into PIC X(3): no match (3 e))           -> HANDLED=EC-OO-METHOD, G=ABC
      *>   TWO   one argument for two formals, neither OPTIONAL (1)     -> HANDLED=EC-OO-METHOD, X3=DEF
      *>   FR    no RETURNING for a method that declares one (1)        -> HANDLED=EC-OO-METHOD, X3=DEF
      *>   SHOW  BY CONTENT PIC 9V9 1.5: no MOVE to PIC X(3) (4 d))     -> HANDLED=EC-OO-METHOD
      *>   RET   PIC 9V99 returned into PIC X(4): no MOVE (7)           -> HANDLED=EC-OO-METHOD, R4=----
      *>   SHOW  PIC X(3) "DEF" into PIC X(3): match                    -> SHOW:DEF, X3=XYZ
      *>   NUM   PIC 9(4) 0042 into PIC 9(4): match                     -> NUM:0042, N4=0043
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7520A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7520A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ  USAGE OBJECT REFERENCE C7520A.
       01 G.
          05 G1 PIC X(3) VALUE "ABC".
       01 X3  PIC X(3) VALUE "DEF".
       01 X4  PIC X(4) VALUE "WXYZ".
       01 N4  PIC 9(4) VALUE 42.
       01 N6  PIC 9(6) VALUE 123456.
       01 D2  PIC 9V9 VALUE 1.5.
       01 R4  PIC X(4) VALUE "----".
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
           INVOKE C7520A "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW" USING X4
           DISPLAY "X4=" X4
           INVOKE OBJ "NUM" USING N6
           DISPLAY "N6=" N6
           INVOKE OBJ "SHOW" USING G
           DISPLAY "G=" G
           INVOKE OBJ "TWO" USING X3
           DISPLAY "X3=" X3
           INVOKE OBJ "FR" USING X3
           DISPLAY "X3=" X3
           INVOKE OBJ "SHOW" USING BY CONTENT D2
           INVOKE OBJ "RET" RETURNING R4
           DISPLAY "R4=" R4
           INVOKE OBJ "SHOW" USING X3
           DISPLAY "X3=" X3
           INVOKE OBJ "NUM" USING N4
           DISPLAY "N4=" N4
           DISPLAY "END".
           STOP RUN.
       END PROGRAM P7520A.

       IDENTIFICATION DIVISION.
       CLASS-ID. C7520A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "SHOW:" L
           MOVE "XYZ" TO L.
       END METHOD SHOW.
       METHOD-ID. NUM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       PROCEDURE DIVISION USING LN.
           DISPLAY "NUM:" LN
           ADD 1 TO LN.
       END METHOD NUM.
       METHOD-ID. TWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(3).
       01 LB PIC X(3).
       PROCEDURE DIVISION USING LA LB.
           DISPLAY "TWO:" LA
           MOVE "TTT" TO LA.
       END METHOD TWO.
       METHOD-ID. FR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF PIC X(3).
       01 LR PIC X(3).
       PROCEDURE DIVISION USING LF RETURNING LR.
           DISPLAY "FR:" LF
           MOVE "FFF" TO LF
           MOVE "RET" TO LR.
       END METHOD FR.
       METHOD-ID. RET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LRN PIC 9V99.
       PROCEDURE DIVISION RETURNING LRN.
           DISPLAY "RET:"
           MOVE 1.25 TO LRN.
       END METHOD RET.
       END OBJECT.
       END CLASS C7520A.
