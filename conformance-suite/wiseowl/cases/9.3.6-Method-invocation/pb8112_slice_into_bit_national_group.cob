*>--- conformance-case
*> id: pb8112_slice_into_bit_national_group
*> rules: [2014-SR-14.8.1.2.1-L2.2, 2014-SR-14.9.22.2-5, 2014-GR-14.9.22.3-7, GR-14.8.2.3.2-L2.2, SR-14.9.23.3-5, GR-14.9.23.4-7, GR-9.3.6-L3.3]
*> accept: {from: 2014}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8112. LEGALITY. The rules of conformance apply to the arguments of INVOKE (§2014:14.9.22.2 SR5, §2023:14.9.23.3 SR5), and
*> "A bit group item matches an elementary bit data item described with the same number of boolean
*> positions" and "A national group item matches an elementary data item of usage national described with the same number of
*> national character positions" (§2014:14.8.1.2.1, §2023:14.8.2.3.2, "Additionally" b) and c)). 8 positions of B16 opposite a bit
*> group of 8, 4 positions of N8 opposite a national group of 4, and a JUSTIFIED item of 4 national positions all conform, so the
*> program compiles.
*> RESOLUTION. The method is located by §2014:9.3.6 and §2023:9.3.6, whose match rule 3 e) wants the same PICTURE and JUSTIFIED
*> clauses. A group's description has the PICTURE clause 1(8) or N(4) and no JUSTIFIED clause (§2023:13.18.29.4), and WiseOwl COBOL
*> reads the PICTURE clause of a slice as 1(n) or N(n), n being its length (docs/conformance, D-RM1): the slices match and the methods run
*> on them BY REFERENCE. The JUSTIFIED item does not match: "the EC-OO-METHOD exception condition is set to exist", no method runs and
*> the argument is unchanged.
*> BY CONTENT (rule 4 d), a MOVE's validity) the methods run on copies.
*> DERIVATION: TBG makes the first three of 1111 0000 zero; TNG makes position 3 of N8 "Z".
>>TURN EC-OO CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. P8112A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8112A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE C8112A.
01 B16 PIC 1(16) USAGE BIT VALUE B"1111000010101010".
01 N8 PIC N(8) VALUE N"abcdefgh".
01 NJ PIC N(4) JUSTIFIED RIGHT VALUE N"just".
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO.
H-P.
    DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    INVOKE C8112A "NEW" RETURNING O.
    INVOKE O "TBG" USING B16(1:8).
    DISPLAY "B16=" B16.
    INVOKE O "TNG" USING N8(3:4).
    DISPLAY "N8=" N8.
    INVOKE O "TNG" USING NJ.
    DISPLAY "NJ=" NJ.
    INVOKE O "TBG" USING BY CONTENT B16(1:8).
    INVOKE O "TNG" USING BY CONTENT N8(3:4).
    DISPLAY "B16=" B16 " N8=" N8.
    STOP RUN.
END PROGRAM P8112A.

IDENTIFICATION DIVISION.
CLASS-ID. C8112A INHERITS FROM BASE.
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
    MOVE B"000" TO L1.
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
END CLASS C8112A.
