      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L3_3-2
      *> rules: [2014-GR-9.3.6-L3.3, GR-9.3.6-L3.3, 2014-GR-9.3.5.2-6,
      *>    GR-9.3.5.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-23, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.3 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> KD is a reference of MUD, a subclass of MUC, so its class-name is
      *> not the same; KF has the FACTORY phrase and the parameter of TK
      *> has not. The parameter of TKO has the ONLY phrase and that of
      *> TKF the FACTORY phrase: KO and KF, described with the same
      *> phrase, match them; K, which has neither phrase, matches
      *> neither of them. N3 and N4 are numeric display items that differ in the
      *> PICTURE clause alone. JFR is described with MUJ, an interface that
      *> inherits from MUI: a SET statement could store it in the parameter
      *> of TI, but the interface-name is not the same, so TI does not
      *> match.
      *> TX takes PIC X(4) without the JUSTIFIED clause: J, which has it,
      *> does not match. A clause that only the argument has counts as
      *> one that only the parameter has (TJ and X4).
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS MUC
           CLASS MUD
           INTERFACE MUI
           INTERFACE MUJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 U2 USAGE OBJECT REFERENCE.
       01 K  USAGE OBJECT REFERENCE MUC.
       01 KO USAGE OBJECT REFERENCE MUC ONLY.
       01 KD USAGE OBJECT REFERENCE MUD.
       01 KF USAGE OBJECT REFERENCE FACTORY OF MUC.
       01 IFR USAGE OBJECT REFERENCE MUI.
       01 JFR USAGE OBJECT REFERENCE MUJ.
       01 A  PIC ZZ9.
       01 B  PIC ZZ9 BLANK WHEN ZERO.
       01 J  PIC X(4) JUSTIFIED.
       01 X4 PIC X(4).
       01 S  PIC S9(3) SIGN LEADING SEPARATE.
       01 S0 PIC S9(3).
       01 N3 PIC 9(3).
       01 N4 PIC 9(4).
       01 G  PIC S9(3) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "NOMATCH " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
           INVOKE MUC "NEW" RETURNING U
           DISPLAY "D1 universal"
           INVOKE U "TU" USING U2
           INVOKE U "TU" USING K
           DISPLAY "D2 interface"
           INVOKE U "TI" USING IFR
           INVOKE U "TI" USING K
           INVOKE U "TI" USING JFR
           DISPLAY "D3 class"
           INVOKE U "TK" USING K
           INVOKE U "TK" USING KO
           INVOKE U "TK" USING U2
           INVOKE U "TK" USING KD
           INVOKE U "TK" USING KF
           DISPLAY "D3 ONLY"
           INVOKE U "TKO" USING KO
           INVOKE U "TKO" USING K
           DISPLAY "D3 FACTORY"
           INVOKE U "TKF" USING KF
           INVOKE U "TKF" USING K
           DISPLAY "E BWZ"
           INVOKE U "TB" USING B
           INVOKE U "TB" USING A
           DISPLAY "E JUST"
           INVOKE U "TJ" USING J
           INVOKE U "TJ" USING X4
           DISPLAY "E JUST ADDED"
           INVOKE U "TX" USING X4
           INVOKE U "TX" USING J
           DISPLAY "E SIGN"
           INVOKE U "TS" USING S
           INVOKE U "TS" USING S0
           DISPLAY "E USAGE"
           INVOKE U "TG" USING G
           INVOKE U "TG" USING S0
           DISPLAY "E PICTURE"
           INVOKE U "TP" USING N3
           INVOKE U "TP" USING N4
           DISPLAY "END"
           STOP RUN.
       END PROGRAM MU.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. MUI.
       PROCEDURE DIVISION.
       END INTERFACE MUI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. MUJ INHERITS FROM MUI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE MUI.
       END INTERFACE MUJ.
       IDENTIFICATION DIVISION.
       CLASS-ID. MUC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS MUC
           INTERFACE MUI.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TU.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TU".
       END METHOD TU.
       METHOD-ID. TI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE MUI.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TI".
       END METHOD TI.
       METHOD-ID. TK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE MUC.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TK".
       END METHOD TK.
       METHOD-ID. TKO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE MUC ONLY.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TKO".
       END METHOD TKO.
       METHOD-ID. TKF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE FACTORY OF MUC.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TKF".
       END METHOD TKF.
       METHOD-ID. TB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC ZZ9 BLANK WHEN ZERO.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TB".
       END METHOD TB.
       METHOD-ID. TJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4) JUSTIFIED.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TJ".
       END METHOD TJ.
       METHOD-ID. TX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TX".
       END METHOD TX.
       METHOD-ID. TS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(3) SIGN LEADING SEPARATE.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TS".
       END METHOD TS.
       METHOD-ID. TG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(3) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TG".
       END METHOD TG.
       IDENTIFICATION DIVISION.
       METHOD-ID. TP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9(3).
       PROCEDURE DIVISION USING P.
           DISPLAY " bound TP".
       END METHOD TP.
       END OBJECT.
       END CLASS MUC.
       IDENTIFICATION DIVISION.
       CLASS-ID. MUD INHERITS FROM MUC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MUC.
       END CLASS MUD.
