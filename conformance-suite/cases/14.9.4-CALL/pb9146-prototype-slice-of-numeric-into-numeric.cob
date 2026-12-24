*>--- conformance-case
*> id: pb9146-prototype-slice-of-numeric-into-numeric
*> rules: [SR-14.9.4.3-25, 2014-SR-14.9.4.2-25]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> A slice of a numeric item is an alphanumeric item (GR6), so it has no PICTURE clause of a numeric item and does not conform to a
*> numeric formal parameter, whatever its length (14.8.2.3.2).
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146KP PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9(2).
PROCEDURE DIVISION USING BY REFERENCE A.
END PROGRAM N9146KP.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146KM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM N9146KP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9(7) VALUE 1234567.
PROCEDURE DIVISION.
MAIN-P.
    CALL N9146KP USING K (3:2)
    STOP RUN.
END PROGRAM N9146KM.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146KP.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9(2).
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY A
    GOBACK.
END PROGRAM N9146KP.
