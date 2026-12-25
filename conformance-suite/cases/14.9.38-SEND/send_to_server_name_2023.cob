*>--- conformance-case
*> id: send_to_server_name_2023
*> rules: [SR-14.9.38.3-2, FMT-14.9.38.2, GR-14.9.38.4-5]
*> accept: {from: 2023}
*> requires: [A.3-4, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.38.3 SR2: "Message-server-name-1 is the name of a message server run unit." It is a name of its own, which the
*> program does not declare, and it takes the place of literal-1. §2023:14.9.38.4 GR5: "If such a run unit is not identified,
*> the EC-MCS-NO-SERVER exception condition is set to exist, and the execution of the SEND statement is unsuccessful."
*> No message server of the name is running, so the SEND to the name and the SEND to the literal have that condition.
*> Fails if the compiler refuses the name as undeclared, or if the SEND to it has another result than to the literal.
>>TURN EC-MCS-NO-SERVER CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SENDNAME23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M PIC X(4) VALUE "TEXT".
01 T USAGE MESSAGE-TAG.
PROCEDURE DIVISION.
MAIN-P.
    SEND TO NO-SUCH-SERVER-23 FROM M RETURNING T
        ON EXCEPTION DISPLAY "NAME " FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "NAME SENT"
    END-SEND
    SEND TO "NO-SUCH-SERVER-23" FROM M RETURNING T
        ON EXCEPTION DISPLAY "LITERAL " FUNCTION EXCEPTION-STATUS
        NOT ON EXCEPTION DISPLAY "LITERAL SENT"
    END-SEND
    STOP RUN.
