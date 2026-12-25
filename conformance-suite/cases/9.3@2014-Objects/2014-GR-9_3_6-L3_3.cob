      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L3_3
      *> rules: [2014-GR-9.3.6-L3.3,
      *>    2014-FMT-12.3.6.1,
      *>    GR-9.3.6-L3.3]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.3 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> TQ and TP: DECIMAL-POINT IS COMMA is in effect for MXD alone, so
      *> the comma of TQ and the period of TP match in MXC only. TL has a
      *> LOCALE phrase with a locale-name and TN one without: L4, without
      *> one, matches TN alone, and L1, with one, does not.
      *> MXQ: DECIMAL-POINT IS COMMA is in effect for the program that
      *> invokes and not for MXC, so neither TQ nor TP of MXC matches.
      *> A compiler that looks for the clause in the program only when
      *> the class has it binds both.
      *> The program MXQ has the clause too: its Q matches TQ of MXD,
      *> where both have it, and not TQ of MXC, where MXQ alone has it.
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "$"
           LOCALE LA IS SUITE-LOCALE
           LOCALE LB IS SUITE-LOCALE-2.
       REPOSITORY.
           CLASS MXC
           CLASS MXD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 V USAGE OBJECT REFERENCE.
       01 C PIC $$9.
       01 Z PIC ZZ9.
       01 Q PIC ZZ9,99.
       01 W PIC ZZ9.99.
       01 L1 PIC $Z9.99 LOCALE IS LA SIZE IS 8.
       01 L2 PIC $Z9.99 LOCALE IS LB SIZE IS 8.
       01 L3 PIC $Z9.99 LOCALE IS LA SIZE IS 9.
       01 L4 PIC $Z9.99 LOCALE SIZE IS 8.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "NOMATCH " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
           INVOKE MXC "NEW" RETURNING U
           INVOKE MXD "NEW" RETURNING V
           DISPLAY "CURRENCY"
           INVOKE U "TC" USING C
           INVOKE V "TC" USING C
           DISPLAY "DECIMAL-POINT"
           INVOKE U "TQ" USING Q
           INVOKE V "TQ" USING Q
           INVOKE U "TP" USING W
           INVOKE V "TP" USING W
           DISPLAY "LOCALE"
           INVOKE U "TL" USING L1
           INVOKE U "TL" USING L2
           INVOKE U "TL" USING L3
           INVOKE U "TL" USING L4
           INVOKE U "TN" USING L4
           INVOKE U "TN" USING L1
           DISPLAY "DECIMAL-POINT OF THE PROGRAM"
           CALL "MXQ"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM MX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MXQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS MXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 Q PIC ZZ9,99.
       01 W PIC ZZ9.99.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS MXC
           CLASS MXD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 V USAGE OBJECT REFERENCE.
       01 Q PIC ZZ9,99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "NOMATCH " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
           INVOKE MXC "NEW" RETURNING U
           INVOKE U "TQ" USING Q
           INVOKE U "TP" USING W
           GOBACK.
           DISPLAY "DECIMAL-POINT IS COMMA IN THE CALLER"
           INVOKE MXC "NEW" RETURNING U
           INVOKE MXD "NEW" RETURNING V
           INVOKE U "TQ" USING Q
           INVOKE V "TQ" USING Q
           EXIT PROGRAM.
       END PROGRAM MXQ.
       IDENTIFICATION DIVISION.
       CLASS-ID. MXC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "$"
           LOCALE LX IS SUITE-LOCALE.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $$9.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TC".
       END METHOD TC.
       METHOD-ID. TQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC ZZ9,99.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TQ".
       END METHOD TQ.
       METHOD-ID. TP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC ZZ9.99.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TP".
       END METHOD TP.
       IDENTIFICATION DIVISION.
       METHOD-ID. TN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $Z9.99 LOCALE SIZE IS 8.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TN".
       END METHOD TN.
       METHOD-ID. TL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $Z9.99 LOCALE IS LX SIZE IS 8.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TL".
       END METHOD TL.
       METHOD-ID. TA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TA".
       END METHOD TA.
       END OBJECT.
       END CLASS MXC.
       IDENTIFICATION DIVISION.
       CLASS-ID. MXD INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "CAD" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC $$9.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TC OF D".
       END METHOD TC.
       METHOD-ID. TQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC ZZ9,99.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TQ OF D".
       END METHOD TQ.
       IDENTIFICATION DIVISION.
       METHOD-ID. TP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC ZZ9.99.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TP OF D".
       END METHOD TP.
       END OBJECT.
       END CLASS MXD.
