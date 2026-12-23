*>--- conformance-case
*> id: rc17-as-nested-sibling-not-common
*> rules: [SR-14.9.4.3-15, 2002-SR-14.8.4.2-15, 2014-SR-14.9.4.2-15]
*> source-format: free
*>---
*> §2023:14.9.4.3 SR15: RC17HA is a sibling of the calling program RC17HB and is not
*> common, so it is neither directly contained in RC17HB nor a common program.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17H.
PROCEDURE DIVISION.
    CALL "RC17HB" AS NESTED
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17HA.
PROCEDURE DIVISION.
    GOBACK.
END PROGRAM RC17HA.
IDENTIFICATION DIVISION.
PROGRAM-ID. RC17HB.
PROCEDURE DIVISION.
    CALL "RC17HA" AS NESTED
    GOBACK.
END PROGRAM RC17HB.
END PROGRAM RC17H.
