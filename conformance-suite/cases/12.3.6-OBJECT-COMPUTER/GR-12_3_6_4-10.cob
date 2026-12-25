*>--- conformance-case
*> id: GR-12_3_6_4-10
*> rules: [GR-12.3.6.4-10, 2002-GR-12.2.5.3-10, 2014-GR-12.3.5.3-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.6.4 GR10: "When the PROGRAM COLLATING SEQUENCE clause is not specified and the source unit is not contained within a
*> source unit for which a PROGRAM COLLATING SEQUENCE clause is specified, the initial program collating sequences are
*> the native alphanumeric collating sequence and the native national collating sequence."
*> The alphabets ONE-X and ONE-N give A and B one position, so A = B where they are the program collating sequence; in a
*> native sequence the two characters have two positions. CSEQ defines both alphabets and has no clause: it is native. It is not
*> contained in S23WITH, which has the clause, although it stands after it, is called by it and an OBJECT-COMPUTER
*> paragraph is there. S23WITH contains S23WINN, for which the exception holds: A = B there.
*> Fails if an alphabet that no clause names is used, if the sequence of the caller is used in a separate program, or
*> if the contained program is native.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23WITH.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS ONE-X ONE-N.
SPECIAL-NAMES.
    ALPHABET ONE-X IS "A" ALSO "B"
    ALPHABET ONE-N FOR NATIONAL IS N"A" ALSO N"B".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
PROCEDURE DIVISION.
MAIN-P.
    IF XA = "B" AND NA = N"B"
        DISPLAY "THE CLAUSE: ONE POSITION"
    ELSE
        DISPLAY "THE CLAUSE: TWO POSITIONS"
    END-IF
    CALL "S23WINN"
    CALL "CSEQ"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23WINN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
PROCEDURE DIVISION.
SUB-P.
    IF XA = "B" AND NA = N"B"
        DISPLAY "CONTAINED: ONE POSITION"
    ELSE
        DISPLAY "CONTAINED: TWO POSITIONS"
    END-IF
    GOBACK.
END PROGRAM S23WINN.
END PROGRAM S23WITH.
IDENTIFICATION DIVISION.
PROGRAM-ID. CSEQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER.
SPECIAL-NAMES.
    ALPHABET ONE-X IS "A" ALSO "B"
    ALPHABET ONE-N FOR NATIONAL IS N"A" ALSO N"B".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
PROCEDURE DIVISION.
SUB-P.
    IF XA = "B"
        DISPLAY "NO CLAUSE, ALPHANUMERIC: ONE POSITION"
    ELSE
        DISPLAY "NO CLAUSE, ALPHANUMERIC: TWO POSITIONS"
    END-IF
    IF NA = N"B"
        DISPLAY "NO CLAUSE, NATIONAL: ONE POSITION"
    ELSE
        DISPLAY "NO CLAUSE, NATIONAL: TWO POSITIONS"
    END-IF
    GOBACK.
END PROGRAM CSEQ.
