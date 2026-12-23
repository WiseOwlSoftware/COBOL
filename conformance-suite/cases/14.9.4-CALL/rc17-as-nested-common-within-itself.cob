*>--- conformance-case
*> id: rc17-as-nested-common-within-itself
*> rules: [SR-14.9.4.3-15, 2002-SR-14.8.4.2-15, 2014-SR-14.9.4.2-15]
*> source-format: free
*>---
*> §2023:14.9.4.3 SR15: "literal-1 shall be the same as the program-name specified in the
*> PROGRAM-ID paragraph of a program that is either directly contained in the calling
*> program or a common program". A common program is not referenced from the programs
*> contained in it (§2023:8.4.6.3), so RC17IC cannot name RC17IB, which contains it.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17I.
PROCEDURE DIVISION.
    CALL "RC17IB" AS NESTED
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17IB IS COMMON PROGRAM.
PROCEDURE DIVISION.
    CALL "RC17IC" AS NESTED
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17IC.
PROCEDURE DIVISION.
    CALL "RC17IB" AS NESTED
    GOBACK.
END PROGRAM RC17IC.
END PROGRAM RC17IB.
END PROGRAM RC17I.
