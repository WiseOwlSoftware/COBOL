*>--- conformance-case
*> id: external_file_split_keys_differ
*> rules: [GR-12.4.5.3-1]
*> accept: {from: 2023}
*> requires: [A.3-40, A.3-46]
*> files: [S23XKSAM.cbl, S23XKPRM.cbl, S23XKALT.cbl]
*> compilations: ["S23XKSAM.cbl", "S23XKPRM.cbl", "S23XKALT.cbl", "{self}"]
*> source-format: free
*>---
*> §2023:12.4.5.3 GR1: the file control entries of an external file shall have j) "The same data description entry for
*> data-name-5 and each data-name-6 as well as their relative location within the associated record" and k) the same
*> for data-name-2 and each data-name-3, the items of a SOURCE phrase. The key PK is made of KA and KB, the key AK of
*> KC and KD. S23XKSAM has the same entry and is called. S23XKPRM has KE as the second item of PK, S23XKALT as the
*> second item of AK; KE has the PICTURE of KB and KD and stands at another location. A call that finds a violation
*> sets EC-EXTERNAL-FILE-MISMATCH to exist and is not successful (§2023:14.9.4.4 GR3). Each called program is a
*> compilation of its own. Fails if only the first item of a SOURCE phrase is compared, or no such key at all.
>>TURN EC-EXTERNAL-FILE-MISMATCH CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. S23XKMAI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT XF ASSIGN TO "S23XK.DAT"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS PK SOURCE IS KA KB
        ALTERNATE RECORD KEY IS AK SOURCE IS KC KD.
DATA DIVISION.
FILE SECTION.
FD XF IS EXTERNAL.
01 XF-REC.
   05 KA PIC X(2).
   05 KB PIC X(2).
   05 KC PIC X(2).
   05 KD PIC X(2).
   05 KE PIC X(2).
WORKING-STORAGE SECTION.
01 WHAT PIC X(20).
PROCEDURE DIVISION.
MAIN-P.
    CALL "S23XKSAM"
        ON EXCEPTION MOVE "ENTRIES THAT AGREE" TO WHAT PERFORM NAMED-P
        NOT ON EXCEPTION DISPLAY "ENTRIES THAT AGREE: CALLED"
    END-CALL
    CALL "S23XKPRM"
        ON EXCEPTION MOVE "RECORD KEY" TO WHAT PERFORM NAMED-P
        NOT ON EXCEPTION DISPLAY "RECORD KEY: CALLED"
    END-CALL
    CALL "S23XKALT"
        ON EXCEPTION MOVE "ALTERNATE RECORD KEY" TO WHAT PERFORM NAMED-P
        NOT ON EXCEPTION DISPLAY "ALTERNATE RECORD KEY: CALLED"
    END-CALL
    STOP RUN.
NAMED-P.
    IF FUNCTION EXCEPTION-STATUS = "EC-EXTERNAL-FILE-MISMATCH"
        DISPLAY FUNCTION TRIM (WHAT) ": FILE MISMATCH"
    ELSE
        DISPLAY FUNCTION TRIM (WHAT) ": ANOTHER CONDITION"
    END-IF.
END PROGRAM S23XKMAI.
