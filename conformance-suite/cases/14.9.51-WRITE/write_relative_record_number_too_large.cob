*>--- conformance-case
*> id: write_relative_record_number_too_large
*> rules: [2002-GR-14.8.47.3-29, 2014-GR-14.9.47.3-30, GR-14.9.51.4-33,
*>    2002-GR-14.8.47.3-25]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.51.4 GR33 c) (§2014:14.9.47.3 GR30, §2002:14.8.47.3 GR29): the invalid key condition exists "When
*> the number of significant digits in the relative record number is larger than the size of the relative key
*> data item specified for the file", and the I-O status is 24.
*> The relative key item has one digit. In the sequential access mode the records get the numbers 1 to 10, and 10
*> has two digits: the tenth WRITE statement is unsuccessful.
*> A compiler that writes the record displays WRITTEN for it, with a key of 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRRNTL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "wrrntl.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS K FILE STATUS IS S.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 K PIC 9.
01 KX PIC X.
01 S PIC XX.
01 I PIC 99.
01 E PIC Z9.
PROCEDURE DIVISION.
P1.
    OPEN OUTPUT F
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
        MOVE "DATA" TO R
        MOVE I TO E
        WRITE R
            INVALID KEY DISPLAY E " INVALID KEY " S
            NOT INVALID KEY
                IF I > 8
                    MOVE K TO KX
                    DISPLAY E " WRITTEN " S " KEY " KX
                END-IF
        END-WRITE
    END-PERFORM
    CLOSE F
    STOP RUN.
