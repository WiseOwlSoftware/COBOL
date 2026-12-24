*>--- conformance-case
*> id: send_zero_length_message
*> rules: [GR-14.9.38.4-1]
*> accept: {from: 2023}
*> requires: [A.3-46, A.3-4]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.38.4 GR1: "The number of character positions of identifier-1 shall not be zero nor larger than the message server allows. If so
*> and checking for that exception is enabled, the EC-MCS-MESSAGE-LENGTH exception is set to exist". No server SRVZERO runs, so an implementation that skips the length test
*> raises EC-MCS-NO-SERVER instead, which the one-byte message shows.
>>TURN EC-MCS CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SENDZERO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SP PIC X(4) VALUE SPACES.
01 T USAGE MESSAGE-TAG.
PROCEDURE DIVISION.
M.
    SEND TO SRVZERO FROM FUNCTION TRIM(SP) RETURNING T
        ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "BAD"
    END-SEND.
    MOVE "A" TO SP.
    SEND TO SRVZERO FROM FUNCTION TRIM(SP) RETURNING T
        ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "BAD"
    END-SEND.
    STOP RUN.
