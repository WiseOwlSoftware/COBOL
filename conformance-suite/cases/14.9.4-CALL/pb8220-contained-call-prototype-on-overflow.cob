*>--- conformance-case
*> id: pb8220-contained-call-prototype-on-overflow
*> rules: [2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1, FMT-14.9.4.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8220. The REPOSITORY paragraph of the containing program declares the prototype, and the contained program's CALL
*> names it. The program-prototype format prints the ON EXCEPTION and NOT ON EXCEPTION phrases and no other (§2002:14.8.4.1 and
*> §2014:14.9.4.1 Format 3, §2023:14.9.4.2 Format 2). ON OVERFLOW is printed by the on-overflow format of 2002 and 2014 alone,
*> whose target is { identifier-1 | literal-1 } without AS. The data item of the same name in the middle program is not GLOBAL, so
*> the innermost program does not see it (§2023:13.18.27.4 GR2) and the word is the prototype-name there. The control, where that
*> item is GLOBAL, is pb8220_call_data_item_named_as_prototype.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8220DS IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC X(3).
PROCEDURE DIVISION USING L-X.
END PROGRAM P8220DS.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8220D.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM P8220DS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN-P.
    CALL "P8220DM"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8220DM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P8220DS PIC X(8) VALUE "P8220NO".
01 Y PIC X(3) VALUE "DEF".
PROCEDURE DIVISION.
Q1.
    CALL "P8220DI"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8220DI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Y PIC X(3) VALUE "DEF".
PROCEDURE DIVISION.
Q1.
    CALL P8220DS USING Y
        ON OVERFLOW DISPLAY "NOT FOUND"
    END-CALL
    GOBACK.
END PROGRAM P8220DI.
END PROGRAM P8220DM.
END PROGRAM P8220D.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8220DS.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC X(3).
PROCEDURE DIVISION USING L-X.
P1.
    DISPLAY "SUB " L-X
    GOBACK.
END PROGRAM P8220DS.
