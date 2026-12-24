*>--- conformance-case
*> id: exception_location_arms
*> rules: [RV-15.30.3-2, RV-15.31.3-2, RV-15.32.3-2]
*> accept: {from: 2023}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> ISO §2023:15.30.3 RV2 and §2023:15.31.3 RV2, the arms pb63 leaves out, each through both functions (L= and N=):
*>  2 a) "If the last exception status indicates that no exception condition was raised, the returned value is one ...
*>       space character", with the LOCATION option in force: OFF, length 1.
*>  2 b) 1. "In the case of a propagated exception condition, the name is that of the function, method, or program in which
*>       the exception condition that was propagated actually occurred": by GOBACK RAISING EXCEPTION (Rc-Dn)
*>       and by the PROPAGATE directive through a program between them (Rc-Up; the condition occurs in Rc-In).
*>  2 b) 2. a. no procedure-name (Rc-Dn), b. a paragraph in a section, c. a section alone (Rc-In).
*>  The names keep the case they are written in. §2023:15.32.3 RV2: a condition that PERFORM evaluates after its body has
*>  run belongs to the PERFORM statement and its line, not to the last statement of the body.
*> The source line identifier is removed (INSPECT turns every digit into a space): it is implementor-defined.
>>TURN EC-USER EC-BOUND CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. Rc-Main.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TB.
  05 EL PIC 9 OCCURS 3 VALUE 1.
01 I PIC 99 VALUE 3.
01 R PIC 99 VALUE 0.
01 LOC PIC X(60).
01 LOCN PIC N(60).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
  USE AFTER EXCEPTION CONDITION EC-ALL.
H-P.
  MOVE FUNCTION EXCEPTION-LOCATION TO LOC
  MOVE FUNCTION EXCEPTION-LOCATION-N TO LOCN
  INSPECT LOC REPLACING ALL "0" BY " " "1" BY " " "2" BY " " "3" BY " " "4" BY " "
    "5" BY " " "6" BY " " "7" BY " " "8" BY " " "9" BY " "
  INSPECT LOCN REPLACING ALL N"0" BY N" " N"1" BY N" " N"2" BY N" " N"3" BY N" " N"4" BY N" "
    N"5" BY N" " N"6" BY N" " N"7" BY N" " N"8" BY N" " N"9" BY N" "
  DISPLAY FUNCTION EXCEPTION-STATEMENT (1:8) "L=" LOC (1:32) "|"
  DISPLAY FUNCTION EXCEPTION-STATEMENT (1:8) "N=" FUNCTION DISPLAY-OF(LOCN (1:32)) "|"
  RESUME AT NEXT STATEMENT.
END DECLARATIVES.
Upper-S SECTION.
Start-Up.
  PERFORM UNTIL EL (I) = 5
    ADD 1 TO R
    ADD 1 TO I
  END-PERFORM
  CALL "Rc-Dn"
  CALL "Rc-Up"
  SET LAST EXCEPTION TO OFF
  DISPLAY "OFF L=[" FUNCTION EXCEPTION-LOCATION "]"
  DISPLAY "OFF N=[" FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) "]"
  STOP RUN.
END PROGRAM Rc-Main.
IDENTIFICATION DIVISION.
PROGRAM-ID. Rc-Dn.
PROCEDURE DIVISION RAISING EC-USER-DN.
  GOBACK RAISING EXCEPTION EC-USER-DN.
END PROGRAM Rc-Dn.
>>PROPAGATE ON
IDENTIFICATION DIVISION.
PROGRAM-ID. Rc-Up.
PROCEDURE DIVISION.
Between-P.
  CALL "Rc-In"
  GOBACK.
END PROGRAM Rc-Up.
IDENTIFICATION DIVISION.
PROGRAM-ID. Rc-In.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TB.
  05 EL PIC 9 OCCURS 3 VALUE 1.
01 I PIC 99 VALUE 7.
PROCEDURE DIVISION.
Only-Sect SECTION.
  MOVE EL (I) TO I
  GOBACK.
END PROGRAM Rc-In.
