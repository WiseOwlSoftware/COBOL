*>--- conformance-case
*> id: SR-12_4_5_7_3-1
*> rules: [SR-12.4.5.7.3-1, 2014-SR-12.4.4.6.2-1]
*> accept: {from: 2014}
*> requires: [A.3-41]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.7.3 SR1 and §2014:12.4.4.6.2 SR1: "Alphabet-name-1 shall reference an alphabet that defines an
*> alphanumeric collating sequence."
*> REV defines one: C, B, A, in this order. The clause of the file control entry references it, first alone, then in
*> the FOR ALPHANUMERIC phrase, and the records of both files are read in that sequence, whatever the native one is.
*> The refused side, a national alphabet, is shown by the flag test pb1074-file-collating-alphabet-class.
*> Fails if the alphabet is refused, or if the keys are not in its sequence.
IDENTIFICATION DIVISION.
PROGRAM-ID. COLSEQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET REV FOR ALPHANUMERIC IS "C" "B" "A".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "COLSEQ1.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS F1-KEY COLLATING SEQUENCE IS REV.
    SELECT F2 ASSIGN TO "COLSEQ2.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS F2-KEY COLLATING SEQUENCE FOR ALPHANUMERIC IS REV.
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC.
    05 F1-KEY PIC X.
FD F2.
01 F2-REC.
    05 F2-KEY PIC X.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1 F2
    MOVE "B" TO F1-KEY F2-KEY
    PERFORM WRITE-BOTH
    MOVE "C" TO F1-KEY F2-KEY
    PERFORM WRITE-BOTH
    MOVE "A" TO F1-KEY F2-KEY
    PERFORM WRITE-BOTH
    CLOSE F1 F2
    OPEN INPUT F1 F2
    PERFORM 3 TIMES
        READ F1 NEXT RECORD AT END DISPLAY "END" END-READ
        READ F2 NEXT RECORD AT END DISPLAY "END" END-READ
        DISPLAY F1-REC " " F2-REC
    END-PERFORM
    CLOSE F1 F2
    STOP RUN.
WRITE-BOTH.
    WRITE F1-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    WRITE F2-REC INVALID KEY DISPLAY "REFUSED" END-WRITE.
