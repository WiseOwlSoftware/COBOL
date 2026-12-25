*>--- conformance-case
*> id: receive_ends_after_the_period_2023
*> rules: [GR-14.9.31.4-2]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> §2023:14.9.31.4 GR2: "If the CONTINUE phrase is specified, the RECEIVE statement execution is completed either when the message or
*> an exception is returned from the MCS or when the CONTINUE parameters are completed. In the latter case, the content of
*> identifier-1 will be all space characters and the RECEIVE statement is assumed to be successful."
*> No requestor sends a message. The message control system may give an exception, which then completes the statement before the
*> two seconds are over; otherwise the statement is successful with spaces, and not before the two seconds have passed: at least
*> one second by the clock, which leaves room for its resolution. An exception after two seconds or more is wrong, since the
*> CONTINUE parameters were completed first and "the RECEIVE statement is assumed to be successful".
*> Fails if the statement is successful at once, if it is successful and BUF keeps its content, or if it waits for the period and
*> then reports an exception.
IDENTIFICATION DIVISION.
PROGRAM-ID. RCVWAIT23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RT USAGE MESSAGE-TAG.
01 BUF PIC X(8) VALUE "UNTOUCHD".
01 LEN PIC 9(4) VALUE 0.
01 D8.
   05 HH PIC 99.
   05 MM PIC 99.
   05 SS PIC 99V99.
01 T1 PIC 9(6)V99.
01 T2 PIC 9(6)V99.
PROCEDURE DIVISION.
MAIN-P.
    SET RT TO NULL
    ACCEPT D8 FROM TIME COMPUTE T1 = HH * 3600 + MM * 60 + SS
    RECEIVE FROM RT GIVING BUF LEN CONTINUE AFTER 2 SECONDS
        ON EXCEPTION
            PERFORM TIME-2
            IF T2 - T1 < 2 DISPLAY "COMPLETED AS ALLOWED"
            ELSE DISPLAY "WRONG: AN EXCEPTION AT THE END OF THE PERIOD" END-IF
        NOT ON EXCEPTION
            PERFORM TIME-2
            IF BUF = SPACES AND T2 - T1 >= 1 DISPLAY "COMPLETED AS ALLOWED"
            ELSE DISPLAY "WRONG" END-IF
    END-RECEIVE
    STOP RUN.
TIME-2.
    ACCEPT D8 FROM TIME COMPUTE T2 = HH * 3600 + MM * 60 + SS
    IF T2 < T1 ADD 86400 TO T2 END-IF.
