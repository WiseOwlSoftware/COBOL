*>--- conformance-case
*> id: 2002-GR-14_5_6-5
*> rules: [2002-GR-14.5.6-5, 2014-GR-14.6.6-5, GR-14.6.6-5]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.6 GR5: "For a SORT or MERGE statement specifying an alphabet-name associated with a locale in the
*> COLLATING SEQUENCE phrase, category LC_COLLATE in the associated locale is used for that statement. A locale switch
*> during execution of a SORT or MERGE statement has no effect on the processing of that SORT or MERGE statement." The
*> program collating sequence is the reverse of the letters, and the SORT statement names an alphabet that is the
*> locale. The output procedure checks each record against the one before it with LOCALE-COMPARE. A SORT that uses the
*> program collating sequence, or the order of no locale, prints WRONG in every locale. The input procedure switches the
*> locale to the system default, and the output procedure switches it back before the check: a SORT that follows the
*> switch prints WRONG where the two locales have different orders; where they have the same order, the second sentence
*> of the rule is not shown. No locale-name is used, and the output is the same in every locale.
*> The later texts have the same rule: §2014:14.6.6 GR5, §2023:14.6.6 GR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRTREV.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS REV-SEQ.
SPECIAL-NAMES.
    ALPHABET REV-SEQ IS "z" THRU "a" "Z" THRU "A"
    ALPHABET LOC-SEQ FOR ALPHANUMERIC IS LOCALE.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SW ASSIGN TO "SRTREV".
DATA DIVISION.
FILE SECTION.
SD  SW.
01  SW-R PIC X(2).
WORKING-STORAGE SECTION.
01  P USAGE POINTER.
01  EOF-SW PIC X VALUE "N".
01  LOC-W PIC X(5) VALUE "RIGHT".
01  PREV PIC X(2) VALUE SPACES.
01  CNT PIC 9 VALUE 0.
01  CNT-E PIC Z.
PROCEDURE DIVISION.
MAIN-PARA.
    SORT SW ON ASCENDING KEY SW-R
        COLLATING SEQUENCE IS LOC-SEQ
        INPUT PROCEDURE IS IN-PARA
        OUTPUT PROCEDURE IS OUT-PARA
    DISPLAY "ORDER " LOC-W
    MOVE CNT TO CNT-E
    DISPLAY "COUNT " CNT-E
    STOP RUN.
IN-PARA.
    MOVE "bb" TO SW-R
    RELEASE SW-R
    MOVE "aa" TO SW-R
    RELEASE SW-R
    SET P TO LOCALE LC_ALL
    SET LOCALE LC_ALL TO SYSTEM-DEFAULT
    MOVE "zz" TO SW-R
    RELEASE SW-R
    MOVE "Aa" TO SW-R
    RELEASE SW-R
    MOVE "Bc" TO SW-R
    RELEASE SW-R.
OUT-PARA.
    SET LOCALE LC_ALL TO P
    PERFORM UNTIL EOF-SW = "Y"
        RETURN SW
            AT END MOVE "Y" TO EOF-SW
            NOT AT END PERFORM CHECK-PARA
        END-RETURN
    END-PERFORM.
CHECK-PARA.
    ADD 1 TO CNT
    IF CNT > 1 AND
        FUNCTION LOCALE-COMPARE (PREV SW-R) = ">"
        MOVE "WRONG" TO LOC-W
    END-IF
    MOVE SW-R TO PREV.
