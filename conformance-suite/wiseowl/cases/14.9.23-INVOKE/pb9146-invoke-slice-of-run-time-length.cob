*>--- conformance-case
*> id: pb9146-invoke-slice-of-run-time-length
*> rules: [SR-14.9.23.3-5]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> A formal parameter of a fixed length takes a slice of that length. The length of this one is a data item, so it is not known at
*> compile time, when the rule applies (14.8.1).
IDENTIFICATION DIVISION.
CLASS-ID. C9146V INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. M2.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY A.
END METHOD M2.
END FACTORY.
END CLASS C9146V.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146VM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C9146V.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE C9146V "M2" USING X (3:N)
    STOP RUN.
END PROGRAM N9146VM.
