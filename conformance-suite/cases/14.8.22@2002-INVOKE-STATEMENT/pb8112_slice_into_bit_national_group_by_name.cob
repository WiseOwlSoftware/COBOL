*>--- conformance-case
*> id: pb8112_slice_into_bit_national_group_by_name
*> rules: [2002-SR-14.7.1.2.1-L2.2, 2002-SR-14.8.22.2-5]
*> accept: [2002]
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8112. COBOL-2002 locates a method by its name (§2002:9.3.5) and asks only the conformance rules (§2002:14.8.22.2 SR5):
*> "A bit group item matches an elementary bit data item described with the same number of boolean
*> positions" and "A national group item matches an elementary data item of usage national described with the same number of
*> national character positions" (§2002:14.7.1.2.1 "Additionally" b) and c)). A reference-modified item is an elementary item of its
*> own length and usage (§2002:8.4.2.3.3 GR5 and GR6), so 8 positions of B16 are passed to a bit group of 8 and 4 positions of N8 to a national group of 4,
*> BY REFERENCE: the method's MOVE changes the first of them (B16 position 9, N8 position 3).
IDENTIFICATION DIVISION.
PROGRAM-ID. P8112B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8112B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE C8112B.
01 B16 PIC 1(16) USAGE BIT VALUE B"1111000010101010".
01 N8 PIC N(8) VALUE N"abcdefgh".
01 NJ PIC N(4) JUSTIFIED RIGHT VALUE N"just".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE C8112B "NEW" RETURNING O.
    INVOKE O "TBG" USING B16(9:8).
    DISPLAY "B16=" B16.
    INVOKE O "TNG" USING N8(3:4).
    DISPLAY "N8=" N8.
    INVOKE O "TNG" USING NJ.
    DISPLAY "NJ=" NJ.
    STOP RUN.
END PROGRAM P8112B.

IDENTIFICATION DIVISION.
CLASS-ID. C8112B INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. TBG.
DATA DIVISION.
LINKAGE SECTION.
01 L GROUP-USAGE BIT.
   05 L1 PIC 1(3).
   05 L2 PIC 1(5).
PROCEDURE DIVISION USING L.
    DISPLAY "TBG " L1 " " L2.
    MOVE B"111" TO L1.
END METHOD TBG.
METHOD-ID. TNG.
DATA DIVISION.
LINKAGE SECTION.
01 L GROUP-USAGE NATIONAL.
   05 L1 PIC N(1).
   05 L2 PIC N(3).
PROCEDURE DIVISION USING L.
    DISPLAY "TNG " L1 " " L2.
    MOVE N"Z" TO L1.
END METHOD TNG.
END OBJECT.
END CLASS C8112B.
