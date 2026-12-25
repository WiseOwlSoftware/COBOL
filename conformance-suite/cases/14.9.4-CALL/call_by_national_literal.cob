      *>--- conformance-case
      *> id: call_by_national_literal
      *> rules: [SR-14.9.4.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR2: "Literal-1 shall be an alphanumeric or
      *> national literal and shall not be a zero-length literal." The
      *> national literal names the contained program, so the CALL
      *> succeeds and the NOT ON EXCEPTION phrase is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLNAT.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL N"CALLNATS"
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLNATS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN CALLNATS".
           GOBACK.
       END PROGRAM CALLNATS.
       END PROGRAM CALLNAT.
