      *>--- conformance-case
      *> id: call_by_national_literal
      *> rules: [SR-14.9.4.3-2, 2014-SR-14.9.4.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR2: "Literal-1 shall be an alphanumeric or
      *> national literal and shall not be a zero-length literal." The
      *> national literal names the contained program, so the CALL
      *> succeeds and the NOT ON EXCEPTION phrase is executed. The
      *> second CALL is of the format with AS, for which the same rule
      *> stands (§2014:14.9.4.2 SR2, under the heading of every format).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLNAT.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL N"CALLNATS"
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL.
           CALL N"CALLNATS" AS NESTED.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLNATS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN CALLNATS".
           GOBACK.
       END PROGRAM CALLNATS.
       END PROGRAM CALLNAT.
