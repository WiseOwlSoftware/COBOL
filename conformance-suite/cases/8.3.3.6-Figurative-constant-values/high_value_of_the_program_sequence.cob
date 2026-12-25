*>--- conformance-case
*> id: high_value_of_the_program_sequence
*> rules: [GR-8.3.3.6.4-6, GR-8.3.3.6.4-7, 2014-GR-8.3.1.2.5.3-5, 2002-GR-8.3.1.2.5.3-5, 2014-GR-8.3.1.2.5.3-6,
*>    2002-GR-8.3.1.2.5.3-6, 2014-GR-8.3.1.2.5.3-1, 2002-GR-8.3.1.2.5.3-1,
*>    GR-8.3.3.6.4-1, GR-12.3.7.4-8, 2014-GR-12.3.6.3-8,
*>    2002-GR-12.2.6.3-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.3.6.4 GR6. In the SPECIAL-NAMES paragraph HIGH-VALUE is the character with "the highest ordinal position in the
*> collating sequence used during compilation": so REV, HIGH-VALUE THRU LOW-VALUE, is the native sequence backwards, and NREV the
*> national one. Elsewhere it is the one with "the highest ordinal position in the runtime collating sequence": S23C8HVR, whose
*> program collating sequences are REV and NREV, puts HIGH-VALUES into HX and HN, and S23C8HV, whose sequences are the native
*> ones, finds them to be its own LOW-VALUES, not its HIGH-VALUES. "If the context of the figurative constant requires national
*> characters, the national program collating sequence is used": S23C8HVN has REV for alphanumeric data only, so its national
*> HIGH-VALUES are the native ones. Which characters they are is the implementor's, and is not shown. (The locale arm of GR6 is
*> high_value_in_a_locale.)
*> Fails if HIGH-VALUE is a fixed character, if it is taken from the sequence of the other class, or if the alphabet is not
*> reversed.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8HV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 HX PIC X(2).
01 HN PIC N(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE SPACES TO HX HN
    CALL "S23C8HVR" USING HX HN
    PERFORM SHOW-BOTH
    MOVE SPACES TO HX HN
    CALL "S23C8HVN" USING HX HN
    PERFORM SHOW-BOTH
    STOP RUN.
SHOW-BOTH.
    EVALUATE TRUE
        WHEN HX = HIGH-VALUES DISPLAY "ALPHANUMERIC: NATIVE HIGHEST"
        WHEN HX = LOW-VALUES DISPLAY "ALPHANUMERIC: NATIVE LOWEST"
        WHEN OTHER DISPLAY "ALPHANUMERIC: NEITHER"
    END-EVALUATE
    EVALUATE TRUE
        WHEN HN = HIGH-VALUES DISPLAY "NATIONAL: NATIVE HIGHEST"
        WHEN HN = LOW-VALUES DISPLAY "NATIONAL: NATIVE LOWEST"
        WHEN OTHER DISPLAY "NATIONAL: NEITHER"
    END-EVALUATE.
END PROGRAM S23C8HV.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8HVR.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS REV FOR NATIONAL IS NREV.
SPECIAL-NAMES.
    ALPHABET REV IS HIGH-VALUE THRU LOW-VALUE
    ALPHABET NREV FOR NATIONAL IS HIGH-VALUE THRU LOW-VALUE.
DATA DIVISION.
LINKAGE SECTION.
01 HX PIC X(2).
01 HN PIC N(2).
PROCEDURE DIVISION USING HX HN.
MAIN-P.
    MOVE HIGH-VALUES TO HX HN
    GOBACK.
END PROGRAM S23C8HVR.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8HVN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS REV.
SPECIAL-NAMES.
    ALPHABET REV IS HIGH-VALUE THRU LOW-VALUE.
DATA DIVISION.
LINKAGE SECTION.
01 HX PIC X(2).
01 HN PIC N(2).
PROCEDURE DIVISION USING HX HN.
MAIN-P.
    MOVE HIGH-VALUES TO HX HN
    GOBACK.
END PROGRAM S23C8HVN.
