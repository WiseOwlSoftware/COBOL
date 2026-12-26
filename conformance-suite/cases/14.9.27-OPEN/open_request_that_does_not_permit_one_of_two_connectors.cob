*>--- conformance-case
*> id: open_request_that_does_not_permit_one_of_two_connectors
*> rules: [2002-GR-9.1.14-p5, 2014-GR-9.1.14-p5, GR-14.9.27.4-4]
*> accept: {from: 2002}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*>---
*> §2002:9.1.14 p5 and §2014:9.1.14 p5: "the sharing mode for the current OPEN statement shall permit all of the sharing
*> modes and open modes that exist for all other file connectors". §2023:14.9.27.4 GR4, table 19 (table 20 of the older
*> editions): INPUT, SHARING WITH READ ONLY, against connectors that share WITH ALL OTHER is unsuccessful where the most
*> restrictive existing open mode is I-O, and a normal open where it is INPUT.
*> FA is open INPUT and FB is open I-O, both sharing with ALL OTHER. FC asks for INPUT, sharing with READ ONLY: it
*> permits FA and not FB. So the status is 61, whether FA or FB was opened first, and 00 once FB is closed.
*> Fails if the sharing mode of the request is tested against one connector only, the first or the last to be opened.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPNPERMIT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "opnpermi.dat" LOCK MODE IS AUTOMATIC FILE STATUS IS SA.
    SELECT FB ASSIGN TO "opnpermi.dat" LOCK MODE IS AUTOMATIC FILE STATUS IS SB.
    SELECT FC ASSIGN TO "opnpermi.dat" LOCK MODE IS AUTOMATIC FILE STATUS IS SC.
DATA DIVISION.
FILE SECTION.
FD FA.
01 RA PIC X(4).
FD FB.
01 RB PIC X(4).
FD FC.
01 RC PIC X(4).
WORKING-STORAGE SECTION.
01 SA PIC XX.
01 SB PIC XX.
01 SC PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT SHARING WITH NO OTHER FA
    MOVE "DATA" TO RA
    WRITE RA
    CLOSE FA
    OPEN INPUT SHARING WITH ALL OTHER FA
    OPEN I-O SHARING WITH ALL OTHER FB
    OPEN INPUT SHARING WITH READ ONLY FC
    DISPLAY "INPUT FIRST " SA " " SB " " SC
    CLOSE FA FB
    OPEN I-O SHARING WITH ALL OTHER FB
    OPEN INPUT SHARING WITH ALL OTHER FA
    OPEN INPUT SHARING WITH READ ONLY FC
    DISPLAY "I-O FIRST " SB " " SA " " SC
    CLOSE FB
    OPEN INPUT SHARING WITH READ ONLY FC
    DISPLAY "I-O CLOSED " SC
    CLOSE FA FC
    STOP RUN.
END PROGRAM OPNPERMIT.
