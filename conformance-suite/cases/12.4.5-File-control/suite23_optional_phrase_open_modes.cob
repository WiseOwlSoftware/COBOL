*>--- conformance-case
*> id: suite23_optional_phrase_open_modes
*> rules: [GR-12.4.5.3-2]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-34]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.3 GR2: "The OPTIONAL phrase applies only to files opened in the input, I-O, or extend mode. Its
*> specification is required for physical files that are not necessarily present each time the runtime element is
*> executed."
*> No file is present at the start. With the phrase, OPEN INPUT, I-O and EXTEND are successful with the status 05
*> (§2023:9.1.13.2), and the I-O and EXTEND modes create the file, so that a second OPEN sets 00. The OUTPUT mode
*> takes no notice of the phrase: 00. Without the phrase the OPEN INPUT is unsuccessful with 35, which the USE
*> procedure shows; the status is a fatal one, so the procedure ends the run unit.
*> Fails if the phrase is ignored in one of its three modes (35), if it has an effect in the output mode (05), or
*> if a file without the phrase is treated as optional.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23OPTP.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL FI ASSIGN TO "S23OPTPI.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT OPTIONAL FB ASSIGN TO "S23OPTPB.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT OPTIONAL FE ASSIGN TO "S23OPTPE.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT OPTIONAL FO ASSIGN TO "S23OPTPO.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT FN ASSIGN TO "S23OPTPN.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FI.
01 I-REC PIC X(3).
FD FB.
01 B-REC PIC X(3).
FD FE.
01 E-REC PIC X(3).
FD FO.
01 O-REC PIC X(3).
FD FN.
01 N-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON FN.
USE-P.
    DISPLAY "NOT OPTIONAL, INPUT " ST
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN INPUT FI
    DISPLAY "INPUT  " ST
    CLOSE FI
    OPEN I-O FB
    DISPLAY "I-O    " ST
    CLOSE FB
    OPEN I-O FB
    DISPLAY "I-O    " ST
    CLOSE FB
    OPEN EXTEND FE
    DISPLAY "EXTEND " ST
    CLOSE FE
    OPEN EXTEND FE
    DISPLAY "EXTEND " ST
    CLOSE FE
    OPEN OUTPUT FO
    DISPLAY "OUTPUT " ST
    CLOSE FO
    OPEN INPUT FN
    DISPLAY "OPENED " ST
    CLOSE FN
    STOP RUN.
