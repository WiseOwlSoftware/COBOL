*>--- conformance-case
*> id: pb9146_slice_into_any_length_method
*> rules: [SR-14.9.23.3-5, GR-13.18.2.4-1, GR-9.3.6-L3.3, 2014-SR-14.9.22.2-5]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> For a formal parameter described with the ANY LENGTH clause, "its length is considered to match the length of the
*> corresponding argument" (14.8.2.3.2), and the item is "treated as though there were n repetitions of the picture symbol"
*> (13.18.2.4 GR1 b)), n being the length of the argument: here the length of the slice.
*> The method is invoked through a class-name, so that 14.9.23.4 GR7 c), a rule of universal object references, has no part.
*> DERIVATION (X = "abcdefg", N = 2): X (3:2) is "cd", which becomes "zz"; X (5:N) is "ef", which becomes "zz".
IDENTIFICATION DIVISION.
CLASS-ID. C9146A INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MA.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X ANY LENGTH.
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY "M:" A "|"
    MOVE ALL "z" TO A.
END METHOD MA.
END FACTORY.
END CLASS C9146A.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146IM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C9146A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE C9146A "MA" USING X (3:2)
    DISPLAY "X=" X "|"
    INVOKE C9146A "MA" USING X (5:N)
    DISPLAY "X=" X "|"
    STOP RUN.
END PROGRAM N9146IM.
