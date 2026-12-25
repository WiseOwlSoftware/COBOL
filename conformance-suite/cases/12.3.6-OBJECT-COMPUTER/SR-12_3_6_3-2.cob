*>--- conformance-case
*> id: SR-12_3_6_3-2
*> rules: [SR-12.3.6.3-2, GR-8.8.4.2.9-p1, 2014-SR-12.3.5.2-2,
*>    2014-GR-8.8.4.1.1.8-p1, 2002-GR-8.8.4.1.1.8-p1, GR-12.3.7.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.6.3 SR2 and §2014:12.3.5.2 SR2: "Alphabet-name-2 shall reference an alphabet that defines a national collating
*> sequence."
*> REV-NAT defines one: B, then A, then every other character (§2023:12.3.7.4 GR7 k). The clause references it in the FOR
*> NATIONAL phrase, and the comparison of national items follows it: A is after B, and C, which the alphabet does not
*> name, is after A. In S23NTC2 it is the second name of the clause without the phrases, after an alphanumeric alphabet.
*> The refused side, an alphanumeric alphabet in this place, is shown by the flag test
*> alphanumeric_alphabet_for_the_national_sequence.
*> Fails if the alphabet is refused, or if national items are compared by another sequence.
IDENTIFICATION DIVISION.
PROGRAM-ID. NATCOLL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR NATIONAL IS REV-NAT.
SPECIAL-NAMES.
    ALPHABET REV-NAT FOR NATIONAL IS N"B" N"A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NA PIC N VALUE N"A".
01 NB PIC N VALUE N"B".
01 NC PIC N VALUE N"C".
PROCEDURE DIVISION.
    IF NA > NB
        DISPLAY "A AFTER B"
    ELSE
        DISPLAY "A NOT AFTER B"
    END-IF
    IF NC > NA
        DISPLAY "C AFTER A"
    ELSE
        DISPLAY "C NOT AFTER A"
    END-IF
    CALL "S23NTC2"
    STOP RUN.
END PROGRAM NATCOLL.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23NTC2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS REV-ALN REV-NAT.
SPECIAL-NAMES.
    ALPHABET REV-ALN IS "D" "C"
    ALPHABET REV-NAT FOR NATIONAL IS N"B" N"A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NA PIC N VALUE N"A".
01 NB PIC N VALUE N"B".
01 XC PIC X VALUE "C".
01 XD PIC X VALUE "D".
PROCEDURE DIVISION.
    IF NA > NB AND XC > XD
        DISPLAY "SECOND NAME: A AFTER B, C AFTER D"
    ELSE
        DISPLAY "SECOND NAME: ANOTHER ORDER"
    END-IF
    GOBACK.
END PROGRAM S23NTC2.
