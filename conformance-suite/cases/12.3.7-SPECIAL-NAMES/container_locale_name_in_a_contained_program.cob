*>--- conformance-case
*> id: container_locale_name_in_a_contained_program
*> rules: [GR-12.3.7.4-1, 2014-GR-12.3.6.3-1, 2002-GR-12.2.6.3-1,
*>    SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:12.3.7.4 GR1 (§2014:12.3.6.3 GR1 and §2002:12.2.6.3 GR1 the same): the locale-names specified in the SPECIAL-NAMES
*> paragraph of the containing source unit "may be referenced from any directly or indirectly contained source unit". The
*> harness promises that SUITE-LOCALE and SUITE-OTHER-LC-TIME write a date in different ways. The contained program writes the
*> same date with the two locale-names of its container and compares with what the container wrote.
*> Fails if a locale-name is unknown in the contained program or names another locale there.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CLOUT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-TIME.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D1 PIC X(40).
01 D2 PIC X(40).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LOCALE-DATE ("20021231" L1) TO D1
    MOVE FUNCTION LOCALE-DATE ("20021231" L2) TO D2
    IF D1 = D2 DISPLAY "THE LOCALES AGREE" ELSE DISPLAY "THE LOCALES DIFFER" END-IF
    CALL "S23CLIN" USING D1 D2
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CLIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E1 PIC X(40).
01 E2 PIC X(40).
LINKAGE SECTION.
01 D1 PIC X(40).
01 D2 PIC X(40).
PROCEDURE DIVISION USING D1 D2.
MAIN-P.
    MOVE FUNCTION LOCALE-DATE ("20021231" L1) TO E1
    MOVE FUNCTION LOCALE-DATE ("20021231" L2) TO E2
    IF E1 = D1 DISPLAY "L1 IS THAT OF THE CONTAINER" ELSE DISPLAY "L1 IS ANOTHER LOCALE" END-IF
    IF E2 = D2 DISPLAY "L2 IS THAT OF THE CONTAINER" ELSE DISPLAY "L2 IS ANOTHER LOCALE" END-IF
    GOBACK.
END PROGRAM S23CLIN.
END PROGRAM S23CLOUT.
