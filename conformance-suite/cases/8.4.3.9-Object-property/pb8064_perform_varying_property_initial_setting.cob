*>--- conformance-case
*> id: pb8064_perform_varying_property_initial_setting
*> rules: [GR-8.4.3.9.4-2, GR-8.4.3.9.4-3, 2014-GR-8.4.2.9.3-2, 2014-GR-8.4.2.9.3-3, 2002-GR-8.4.2.9.3-2,
*>     2002-GR-8.4.2.9.3-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> "When an object property is used only as a receiving item, a conceptual temporary data item, temp-2, is used
*> in its place. The value of the property is assigned as though the associated set property method were
*> invoked" (§2023:8.4.3.9.4 GR2, §2014:8.4.2.9.3 GR2, §2002:8.4.2.9.3 GR2), so the initial setting of a
*> PERFORM statement's VARYING or AFTER property (§2023:14.9.28.4 GR13a, §2014:14.9.27.3 GR10a, §2002:14.8.27.3
*> GR10a) invokes set and never get. Each augment reads the property and stores it (GR3): get, then set. The
*> UNTIL condition reads it: get.
*> VAL is set to 1, tested (get), augmented (get, set), tested, augmented and tested: "s1 g g s2 g g s3 g".
*> Initialized to 2 and again to 2 inside the outer loop as an AFTER variable: "s2 g g s3 g s2 g g s3 g s2".
*> The initial setting invoked get first (kb/Work PB8064).
IDENTIFICATION DIVISION.
CLASS-ID. PB8064C INHERITS FROM BASE.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS BASE.
FACTORY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC 9 VALUE 0.
PROCEDURE DIVISION.
METHOD-ID. GET PROPERTY VAL.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
   DISPLAY " g" WITH NO ADVANCING MOVE V TO R GOBACK.
END METHOD.
METHOD-ID. SET PROPERTY VAL.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION USING R.
   DISPLAY " s" R WITH NO ADVANCING MOVE R TO V GOBACK.
END METHOD.
END FACTORY.
END CLASS PB8064C.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8064P.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. CLASS PB8064C PROPERTY VAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9.
PROCEDURE DIVISION.
MP.
   DISPLAY "varying:" WITH NO ADVANCING
   PERFORM VARYING VAL OF PB8064C FROM 1 BY 1 UNTIL VAL OF PB8064C > 2 CONTINUE END-PERFORM
   DISPLAY "."
   DISPLAY "after:" WITH NO ADVANCING
   PERFORM VARYING N FROM 1 BY 1 UNTIL N > 2
     AFTER VAL OF PB8064C FROM 2 BY 1 UNTIL VAL OF PB8064C > 2 CONTINUE END-PERFORM
   DISPLAY "."
   DISPLAY "test after:" WITH NO ADVANCING
   PERFORM WITH TEST AFTER VARYING VAL OF PB8064C FROM 1 BY 1 UNTIL VAL OF PB8064C > 1 CONTINUE END-PERFORM
   DISPLAY "."
   STOP RUN.
END PROGRAM PB8064P.
