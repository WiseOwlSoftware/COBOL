*>--- conformance-case
*> id: send_zero_length_message
*> rules: [GR-14.9.38.4-1, GR-14.6.13.1.6-T13.74]
*> accept: {from: 2023}
*> requires: [A.3-46, A.3-4]
*> source-format: free
*>---
*> §2023:14.9.38.4 GR1: "The number of character positions of identifier-1 shall not be zero nor larger than the message server
*> allows. If so and checking for that exception is enabled, the EC-MCS-MESSAGE-LENGTH exception is set to exist".
*> No server SRVZERO runs. Checking is on for the one condition alone, since of two conditions that are both detected "the one that
*> is set to exist is undefined" (§2023:14.6.13.1.1). The rule is of ALL FORMATS: the second SEND is of
*> format 2, to a message tag that is NULL, with the same checking; the last exception status is reset before it, so that the
*> name it displays is not that of the first SEND. The third SEND is the control: a message of one character,
*> with checking for EC-MCS-NO-SERVER alone.
*> Fails if a message of no character is sent, or has another condition, in either format.
>>TURN EC-MCS-MESSAGE-LENGTH CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SENDLEN23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SP PIC X(4) VALUE SPACES.
01 T USAGE MESSAGE-TAG.
PROCEDURE DIVISION.
M.
    SEND TO "SRVZERO" FROM FUNCTION TRIM(SP) RETURNING T
        ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "SENT"
    END-SEND
    SET LAST EXCEPTION TO OFF
    SET T TO NULL
    SEND TO T FROM FUNCTION TRIM(SP)
        ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "SENT"
    END-SEND
    MOVE "A" TO SP
>>TURN EC-MCS-MESSAGE-LENGTH CHECKING OFF
>>TURN EC-MCS-NO-SERVER CHECKING ON
    SEND TO "SRVZERO" FROM FUNCTION TRIM(SP) RETURNING T
        ON EXCEPTION DISPLAY FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "SENT"
    END-SEND
    STOP RUN.
