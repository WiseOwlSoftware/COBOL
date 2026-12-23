      *>--- conformance-case
      *> id: pb8220_call_overflow_or_exception
      *> rules: [1985-FMT-X.5.2.2, 2002-FMT-14.8.4.1,
      *>    2014-FMT-14.9.4.1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8220. The control of the refusals beside it: each
      *> phrase alone, in the format that prints it (§1985:X.5.2.2,
      *> §2002:14.8.4.1 and §2014:14.9.4.1, Formats 1 and 2). P8220NO is
      *> not in the run unit, so the first two calls take their phrase;
      *> the third finds its program and takes NOT ON EXCEPTION. A
      *> statement whose phrase were dropped would print nothing for it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8220H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "P8220NO" USING X
               ON OVERFLOW DISPLAY "OVERFLOW"
           END-CALL
           CALL "P8220NO" USING X
               ON EXCEPTION DISPLAY "EXCEPTION"
           END-CALL
           CALL "P8220HN" USING X
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "FOUND"
           END-CALL
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8220HN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(3).
       PROCEDURE DIVISION USING L-X.
       P1.
           DISPLAY "SUB " L-X.
       END PROGRAM P8220HN.
       END PROGRAM P8220H.
