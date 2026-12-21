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
      *> "The runtime system attempts to locate the method being invoked" using 9.3.6 (OK §2023:14.9.23.4 GR7b),
      *> whose match rule 3 e) asks the same ALIGNED, ANY LENGTH, ..., PICTURE, SIGN and USAGE clauses
      *> (OK §2023:9.3.6 GRL3.3e); method names are unique in a class, so a non-match is rule "6) otherwise, the
      *> EC-OO-METHOD exception condition is set to exist" (OK §2023:9.3.6 GRL2.6): the method does not run and
      *> the argument is unchanged. The checking for EC-OO is enabled (>>TURN), so the declarative runs and
      *> RESUME continues at the next statement.
      *> With the checking on, X4 into PIC X(3) and N6 into PIC 9(4) are refused (14.8.2.3.2 rule 2, the PICTURE
      *> differs); with it off this program compiles, and the two statements are still never bound to SHOW/NUM.
      *> DERIVATION:
      *>   SHOW  PIC X(4) "WXYZ" into PIC X(3): no match (PICTURE)    -> HANDLED=EC-OO-METHOD, X4=WXYZ
      *>   NUM   PIC 9(6) 123456 into PIC 9(4): no match (PICTURE)    -> HANDLED=EC-OO-METHOD, N6=123456
      *>   SHOW  group G "ABC" into PIC X(3): no match (3 e))         -> HANDLED=EC-OO-METHOD, G=ABC
      *>   SHOW  PIC X(3) "DEF" into PIC X(3): match                  -> SHOW:DEF, X3=XYZ
      *>   NUM   PIC 9(4) 0042 into PIC 9(4): match                   -> NUM:0042, N4=0043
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
       01 X3 PIC X(3) VALUE "DEF".
       01 X4 PIC X(4) VALUE "WXYZ".
       01 N4 PIC 9(4) VALUE 42.
       01 N6 PIC 9(6) VALUE 123456.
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
       END OBJECT.
       END CLASS C7520A.
